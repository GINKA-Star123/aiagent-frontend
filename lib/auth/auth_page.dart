import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../identity/user_identity.dart';
import '../theme/app_theme.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({
    super.key,
    required this.onLogin,
    required this.onRegister,
    this.initialApiBaseUrl = '',
    this.onContinueOffline,
  });

  final Future<UserIdentity> Function({
    required String identifier,
    required String password,
    required String baseUrl,
  })
  onLogin;
  final Future<UserIdentity> Function({
    required String email,
    required String username,
    required String password,
    required String baseUrl,
  })
  onRegister;
  final String initialApiBaseUrl;

  /// Enters the local-only chat surface without pretending to be signed in.
  final VoidCallback? onContinueOffline;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late final TextEditingController _identifierController;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  late final TextEditingController _serverController;

  bool _registerMode = false;
  bool _submitting = false;
  bool _obscurePassword = true;
  bool _connectionFailed = false;
  bool _showServerSettings = false;
  String _errorText = '';

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void initState() {
    super.initState();
    _identifierController = TextEditingController();
    _serverController = TextEditingController(text: widget.initialApiBaseUrl);
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _serverController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    _connectionFailed = false;
    final baseUrl = _serverController.text.trim();
    if (baseUrl.isEmpty) {
      setState(() {
        _errorText = '请填写服务器地址。';
      });
      return;
    }

    final password = _passwordController.text;
    if (password.length < 6) {
      setState(() {
        _errorText = '密码至少需要 6 个字符。';
      });
      return;
    }

    if (_registerMode) {
      final email = _emailController.text.trim().toLowerCase();
      final username = _usernameController.text.trim();
      if (!_emailPattern.hasMatch(email)) {
        setState(() {
          _errorText = '请输入有效的邮箱地址。';
        });
        return;
      }
      if (username.runes.length < 2 || username.runes.length > 32) {
        setState(() {
          _errorText = '用户名需为 2–32 个字符，支持中文和中英文混合。';
        });
        return;
      }
      if (password != _confirmController.text) {
        setState(() {
          _errorText = '两次输入的密码不一致。';
        });
        return;
      }
      setState(() {
        _submitting = true;
        _errorText = '';
      });
      try {
        await widget.onRegister(
          email: email,
          username: username,
          password: password,
          baseUrl: baseUrl,
        );
      } catch (error) {
        if (!mounted) {
          return;
        }
        final connectionFailure = ApiClient.isConnectionFailure(error);
        setState(() {
          _connectionFailed = connectionFailure;
          _showServerSettings = connectionFailure;
          _errorText = connectionFailure
              ? '服务器连接失败，请检查网络或服务器地址后重试。'
              : _friendlyError(error);
        });
      } finally {
        if (mounted) {
          setState(() {
            _submitting = false;
          });
        }
      }
      return;
    }

    final identifier = _identifierController.text.trim();
    if (identifier.isEmpty) {
      setState(() {
        _errorText = '请输入邮箱或用户名。';
      });
      return;
    }
    setState(() {
      _submitting = true;
      _errorText = '';
    });
    try {
      await widget.onLogin(
        identifier: identifier,
        password: password,
        baseUrl: baseUrl,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      final connectionFailure = ApiClient.isConnectionFailure(error);
      setState(() {
        _connectionFailed = connectionFailure;
        _showServerSettings = connectionFailure;
        _errorText = connectionFailure
            ? '服务器连接失败，请检查网络或服务器地址后重试。'
            : _friendlyError(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  String _friendlyError(Object error) {
    final text = error.toString();
    if (text.startsWith('Exception: ')) {
      return text.substring('Exception: '.length);
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppTheme.paper,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/branding/ling_icon.png',
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ling Agent',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                              color: AppTheme.ink,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '和绫聊一会儿',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    _registerMode ? '创建账号' : '欢迎回来',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _registerMode ? '先创建一个属于你的账号，之后可以继续你们的对话。' : '登录后继续你们的对话。',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppTheme.muted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.line),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.ink.withValues(alpha: 0.04),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_registerMode) ...[
                            TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: '邮箱',
                                helperText: '只保存在本机，作为登录别名。',
                                prefixIcon: Icon(Icons.mail_outline),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _usernameController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: '用户名',
                                helperText: '2–32 个字符，支持中文，服务端唯一。',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                            ),
                          ] else
                            TextField(
                              controller: _identifierController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: '邮箱或用户名',
                                helperText: '邮箱登录需在本机注册过。',
                                prefixIcon: Icon(Icons.account_circle_outlined),
                              ),
                            ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: _registerMode
                                ? TextInputAction.next
                                : TextInputAction.done,
                            onSubmitted: (_) {
                              if (!_registerMode) {
                                _submit();
                              }
                            },
                            decoration: InputDecoration(
                              labelText: '密码',
                              helperText: '至少 6 个字符。',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword ? '显示密码' : '隐藏密码',
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),
                          if (_registerMode) ...[
                            const SizedBox(height: 12),
                            TextField(
                              controller: _confirmController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: '确认密码',
                                prefixIcon: Icon(Icons.lock_reset_outlined),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.dns_outlined,
                                size: 16,
                                color: AppTheme.muted,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  '服务器已配置',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.muted,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _showServerSettings = !_showServerSettings;
                                  });
                                },
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 32),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                child: Text(_showServerSettings ? '收起' : '修改'),
                              ),
                            ],
                          ),
                          if (_showServerSettings) ...[
                            const SizedBox(height: 8),
                            TextField(
                              controller: _serverController,
                              keyboardType: TextInputType.url,
                              autocorrect: false,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _submit(),
                              decoration: const InputDecoration(
                                labelText: '服务器地址',
                                hintText: 'https://api.example.com',
                                helperText: '默认已填写；仅在隧道地址变更时修改。',
                                prefixIcon: Icon(Icons.dns_outlined),
                              ),
                            ),
                          ],
                          if (_errorText.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.cinnabar.withValues(
                                  alpha: 0.06,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                _errorText,
                                style: const TextStyle(
                                  color: AppTheme.cinnabar,
                                  fontSize: 13,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _submitting ? null : _submit,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_submitting) ...[
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Text(
                                  _connectionFailed
                                      ? '重试连接'
                                      : (_registerMode ? '创建账号' : '登录'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: _submitting
                                ? null
                                : () {
                                    setState(() {
                                      _registerMode = !_registerMode;
                                      _errorText = '';
                                      _connectionFailed = false;
                                    });
                                  },
                            child: Text(
                              _registerMode ? '已有账号，去登录' : '没有账号，先注册',
                            ),
                          ),
                          if (widget.onContinueOffline != null) ...[
                            const Divider(height: 22),
                            TextButton.icon(
                              onPressed: _submitting
                                  ? null
                                  : widget.onContinueOffline,
                              icon: const Icon(
                                Icons.cloud_off_outlined,
                                size: 17,
                              ),
                              label: Text(
                                _connectionFailed
                                    ? '继续进入聊天（本地模式）'
                                    : '不登录，先本地进入',
                              ),
                            ),
                            if (_connectionFailed)
                              const Text(
                                '本地模式不会连接服务器，消息只保存在本机；登录后可恢复在线对话。',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  height: 1.45,
                                  color: AppTheme.muted,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '账号与聊天记录按用户隔离。',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: AppTheme.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
