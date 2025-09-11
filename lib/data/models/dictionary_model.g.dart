// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dictionary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DictionaryModel _$DictionaryModelFromJson(Map<String, dynamic> json) =>
    DictionaryModel(
      locale: json['locale'] as String,
      version: json['version'] as String,
      words: (json['words'] as List<dynamic>).map((e) => e as String).toList(),
      blacklist: (json['blacklist'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      whitelist: (json['whitelist'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );

Map<String, dynamic> _$DictionaryModelToJson(DictionaryModel instance) =>
    <String, dynamic>{
      'locale': instance.locale,
      'version': instance.version,
      'words': instance.words,
      'blacklist': instance.blacklist,
      'whitelist': instance.whitelist,
      'lastUpdated': instance.lastUpdated.toIso8601String(),
    };
