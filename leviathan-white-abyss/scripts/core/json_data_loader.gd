class_name JsonDataLoader
extends RefCounted


static func load_versioned_object(
	path: String,
	expected_version: int,
	required_fields: Array = []
) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Data file is missing: %s" % path)
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Data file could not be opened: %s" % path)
		return {}

	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	if parse_error != OK:
		push_error(
			"Invalid JSON in %s at line %d: %s" % [
				path,
				parser.get_error_line(),
				parser.get_error_message(),
			]
		)
		return {}
	if typeof(parser.data) != TYPE_DICTIONARY:
		push_error("Data file must contain a JSON object: %s" % path)
		return {}

	var data: Dictionary = parser.data
	var version: Variant = data.get("schema_version", null)
	if (
		typeof(version) not in [TYPE_INT, TYPE_FLOAT]
		or not is_equal_approx(float(version), float(expected_version))
	):
		push_error(
			"Unsupported schema_version in %s: expected %d, found %s." % [
				path,
				expected_version,
				version if version != null else "missing",
			]
		)
		return {}
	if not validate_required_fields(data, required_fields, path):
		return {}
	return data


static func validate_required_fields(
	data: Dictionary,
	required_fields: Array,
	context: String
) -> bool:
	var valid := true
	for field_variant: Variant in required_fields:
		var field := String(field_variant)
		if data.has(field):
			continue
		push_error("%s is missing required field '%s'." % [context, field])
		valid = false
	return valid


static func index_records(
	data: Dictionary,
	collection_field: String,
	required_fields: Array,
	context: String
) -> Dictionary:
	var collection: Variant = data.get(collection_field, null)
	if typeof(collection) != TYPE_ARRAY:
		push_error("%s.%s must be an array." % [context, collection_field])
		return {}

	var records: Dictionary = {}
	for index: int in range(collection.size()):
		var record_variant: Variant = collection[index]
		var record_context := "%s.%s[%d]" % [context, collection_field, index]
		if typeof(record_variant) != TYPE_DICTIONARY:
			push_error("%s must be an object." % record_context)
			continue
		var record: Dictionary = record_variant
		if not validate_required_fields(record, required_fields, record_context):
			continue
		var record_id := String(record.get("id", ""))
		if record_id.is_empty():
			push_error("%s has an empty id." % record_context)
			continue
		if records.has(record_id):
			push_error("%s contains duplicate id '%s'." % [context, record_id])
			continue
		records[record_id] = record.duplicate(true)
	return records
