// GitHub REST API 的 retrofit 客户端契约（实现见 github_api.g.dart；UA/Accept/Token 由 dioProvider 拦截器注入）。
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'github_dto.dart';

part 'github_api.g.dart';

@RestApi(baseUrl: 'https://api.github.com') abstract class GithubApi {
  factory GithubApi(Dio dio, {String baseUrl}) = _GithubApi;
  @GET('/search/repositories')
  Future<GithubSearchResultDto> searchRepos({@Query('q') required String q, @Query('sort') String? sort, @Query('order') String? order, @Query('per_page') int? perPage, @Query('page') int? page});
  @GET('/repos/{owner}/{repo}') Future<GithubRepoDto> getRepo(@Path('owner') String owner, @Path('repo') String repo);
  @GET('/users/{login}') Future<GithubUserDto> getUser(@Path('login') String login);
}
