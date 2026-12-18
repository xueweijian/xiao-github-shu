// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GithubOwnerDto _$GithubOwnerDtoFromJson(Map<String, dynamic> json) =>
    GithubOwnerDto(
      login: json['login'] as String,
      avatarUrl: json['avatar_url'] as String?,
    );

Map<String, dynamic> _$GithubOwnerDtoToJson(GithubOwnerDto instance) =>
    <String, dynamic>{
      'login': instance.login,
      'avatar_url': instance.avatarUrl,
    };

GithubLicenseDto _$GithubLicenseDtoFromJson(Map<String, dynamic> json) =>
    GithubLicenseDto(spdxId: json['spdx_id'] as String?);

Map<String, dynamic> _$GithubLicenseDtoToJson(GithubLicenseDto instance) =>
    <String, dynamic>{'spdx_id': instance.spdxId};

GithubRepoDto _$GithubRepoDtoFromJson(Map<String, dynamic> json) =>
    GithubRepoDto(
      id: (json['id'] as num).toInt(),
      fullName: json['full_name'] as String,
      name: json['name'] as String,
      owner: GithubOwnerDto.fromJson(json['owner'] as Map<String, dynamic>),
      description: json['description'] as String?,
      stargazersCount: (json['stargazers_count'] as num?)?.toInt() ?? 0,
      forksCount: (json['forks_count'] as num?)?.toInt() ?? 0,
      language: json['language'] as String?,
      license: json['license'] == null
          ? null
          : GithubLicenseDto.fromJson(json['license'] as Map<String, dynamic>),
      topics:
          (json['topics'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      htmlUrl: json['html_url'] as String?,
    );

Map<String, dynamic> _$GithubRepoDtoToJson(GithubRepoDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'full_name': instance.fullName,
      'name': instance.name,
      'owner': instance.owner,
      'description': instance.description,
      'stargazers_count': instance.stargazersCount,
      'forks_count': instance.forksCount,
      'language': instance.language,
      'license': instance.license,
      'topics': instance.topics,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'html_url': instance.htmlUrl,
    };

GithubSearchResultDto _$GithubSearchResultDtoFromJson(
  Map<String, dynamic> json,
) => GithubSearchResultDto(
  totalCount: (json['total_count'] as num?)?.toInt() ?? 0,
  incompleteResults: json['incomplete_results'] as bool? ?? false,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => GithubRepoDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$GithubSearchResultDtoToJson(
  GithubSearchResultDto instance,
) => <String, dynamic>{
  'total_count': instance.totalCount,
  'incomplete_results': instance.incompleteResults,
  'items': instance.items,
};

GithubUserDto _$GithubUserDtoFromJson(Map<String, dynamic> json) =>
    GithubUserDto(
      login: json['login'] as String,
      avatarUrl: json['avatar_url'] as String?,
      name: json['name'] as String?,
      followers: (json['followers'] as num?)?.toInt() ?? 0,
      bio: json['bio'] as String?,
    );

Map<String, dynamic> _$GithubUserDtoToJson(GithubUserDto instance) =>
    <String, dynamic>{
      'login': instance.login,
      'avatar_url': instance.avatarUrl,
      'name': instance.name,
      'followers': instance.followers,
      'bio': instance.bio,
    };
