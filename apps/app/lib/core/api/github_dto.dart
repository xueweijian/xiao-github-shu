// GitHub REST API 的 DTO（只含客户端用到的字段；序列化见 github_dto.g.dart）。
import 'package:json_annotation/json_annotation.dart';

part 'github_dto.g.dart';

@JsonSerializable() class GithubOwnerDto {
  const GithubOwnerDto({required this.login, this.avatarUrl});
  final String login;
  @JsonKey(name: 'avatar_url') final String? avatarUrl;
  factory GithubOwnerDto.fromJson(Map<String, dynamic> json) => _$GithubOwnerDtoFromJson(json);
  Map<String, dynamic> toJson() => _$GithubOwnerDtoToJson(this);
}

@JsonSerializable() class GithubLicenseDto {
  const GithubLicenseDto({this.spdxId});
  @JsonKey(name: 'spdx_id') final String? spdxId;
  factory GithubLicenseDto.fromJson(Map<String, dynamic> json) => _$GithubLicenseDtoFromJson(json);
  Map<String, dynamic> toJson() => _$GithubLicenseDtoToJson(this);
}

/// `GET /repos/{owner}/{repo}` 与搜索 `items[]` 共用结构。
@JsonSerializable() class GithubRepoDto {
  const GithubRepoDto({required this.id, required this.fullName, required this.name, required this.owner, this.description, this.stargazersCount = 0, this.forksCount = 0, this.language, this.license, this.topics = const [], this.createdAt, this.updatedAt, this.htmlUrl});
  final int id;
  @JsonKey(name: 'full_name') final String fullName;
  final String name;
  final GithubOwnerDto owner;
  final String? description;
  @JsonKey(name: 'stargazers_count') final int stargazersCount;
  @JsonKey(name: 'forks_count') final int forksCount;
  final String? language;
  final GithubLicenseDto? license;
  final List<String> topics;
  @JsonKey(name: 'created_at') final String? createdAt;
  @JsonKey(name: 'updated_at') final String? updatedAt;
  @JsonKey(name: 'html_url') final String? htmlUrl;
  factory GithubRepoDto.fromJson(Map<String, dynamic> json) => _$GithubRepoDtoFromJson(json);
  Map<String, dynamic> toJson() => _$GithubRepoDtoToJson(this);
}

/// `GET /search/repositories`
@JsonSerializable() class GithubSearchResultDto {
  const GithubSearchResultDto({this.totalCount = 0, this.incompleteResults = false, this.items = const []});
  @JsonKey(name: 'total_count') final int totalCount;
  @JsonKey(name: 'incomplete_results') final bool incompleteResults;
  final List<GithubRepoDto> items;
  factory GithubSearchResultDto.fromJson(Map<String, dynamic> json) => _$GithubSearchResultDtoFromJson(json);
  Map<String, dynamic> toJson() => _$GithubSearchResultDtoToJson(this);
}

/// `GET /users/{login}`
@JsonSerializable() class GithubUserDto {
  const GithubUserDto({required this.login, this.avatarUrl, this.name, this.followers = 0, this.bio});
  final String login;
  @JsonKey(name: 'avatar_url') final String? avatarUrl;
  final String? name;
  final int followers;
  final String? bio;
  factory GithubUserDto.fromJson(Map<String, dynamic> json) => _$GithubUserDtoFromJson(json);
  Map<String, dynamic> toJson() => _$GithubUserDtoToJson(this);
}
