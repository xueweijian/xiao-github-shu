import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gituncle/core/data/local_store.dart';
import 'package:gituncle/core/providers/app_state.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    LocalStore.init(await SharedPreferences.getInstance());
  });

  test('默认未登录：登录名 / 昵称为空，不预置关注作者', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final state = c.read(appStateProvider);

    expect(state.isLoggedIn, isFalse);
    expect(state.githubConnected, isFalse);
    expect(state.userLogin, '');
    expect(state.userName, '');
    expect(state.followedAuthors, isEmpty);
    expect(state.githubPat, '');
  });

  test('loginWithPat 写入登录态与 PAT，并持久化到本机存储', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final controller = c.read(appStateProvider.notifier);

    controller.loginWithPat(login: 'octocat', name: 'Octo', pat: 'ghp_local_123');

    final state = c.read(appStateProvider);
    expect(state.isLoggedIn, isTrue);
    expect(state.githubConnected, isTrue);
    expect(state.userLogin, 'octocat');
    expect(state.userName, 'Octo');
    expect(state.githubPat, 'ghp_local_123');

    final raw = LocalStore.readJson('app_state') as Map;
    expect(raw['userLogin'], 'octocat');
    expect(raw['userName'], 'Octo');
    expect(raw['githubPat'], 'ghp_local_123');
  });

  test('loginWithPat 空白登录名不写入状态', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final controller = c.read(appStateProvider.notifier);

    controller.loginWithPat(login: '   ', pat: 'ghp_x');
    expect(c.read(appStateProvider).isLoggedIn, isFalse);
  });

  test('logoutGithub 清空登录名 / 昵称 / PAT', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final controller = c.read(appStateProvider.notifier);

    controller.loginWithPat(login: 'octocat', pat: 'ghp_x');
    controller.logoutGithub();

    final state = c.read(appStateProvider);
    expect(state.isLoggedIn, isFalse);
    expect(state.githubConnected, isFalse);
    expect(state.userLogin, '');
    expect(state.userName, '');
    expect(state.githubPat, '');
  });

  test('connectGithub 兼容旧调用：登录名留空时不写入伪用户名', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final controller = c.read(appStateProvider.notifier);

    controller.connectGithub();
    expect(c.read(appStateProvider).userLogin, '');
    expect(c.read(appStateProvider).isLoggedIn, isFalse);

    controller.connectGithub(login: 'octocat');
    expect(c.read(appStateProvider).userLogin, 'octocat');
  });
}
