# Security policy

English | [简体中文](#安全策略)

## Reporting a vulnerability

Please **do not open a public issue** for a security problem.

Report it privately on GitHub: open the **Security** tab of this repository and choose **Report a vulnerability**. Only you and the maintainers can see the report.

Please include:

- the app version (Settings → About) and the platform and system version
- what an attacker could do, and what access they need first
- the steps to reproduce it, or a proof of concept
- whether you want to be credited, and under what name

Use made-up data. Never send a real vault, backup file or master password.

This is a small project without a bug bounty. You will get a reply as soon as possible. Please allow time for a fix to be released before you publish the details.

## Supported versions

Only the latest release and the `main` branch receive security fixes.

## Scope

Especially welcome:

- ways to read vault contents without the master password, from the database, a backup file or memory after locking
- weaknesses in key derivation, encryption or the local network pairing and sync protocol
- ways for another app, website or device to get data through autofill, the clipboard or sync

Out of scope:

- attacks that need a device that is already compromised (rooted, jailbroken or running malware) while the vault is unlocked
- plaintext CSV and JSON files that the user chose to export
- keys and passwords in `test/fixtures/` and in the tests; they are public test data

How the encryption works is described in the [README](README.md#security-design).

---

# 安全策略

[English](#security-policy) | 简体中文

## 报告漏洞

安全问题**不要发公开的 issue**。

请在 GitHub 上私下报告：打开本仓库的 **Security** 标签页，选 **Report a vulnerability**。只有你和维护者能看到内容。

报告里请写上：

- App 版本（设置 → 关于）、平台和系统版本
- 攻击者能做到什么，事先需要什么条件
- 重现步骤，或者能演示问题的代码
- 要不要署名，署什么名字

请用假数据。不要发真实的密码库、备份文件或主密码。

这是个小项目，没有漏洞奖金。收到后会尽快回复。公开细节之前，请留出发布修复版本的时间。

## 支持的版本

只有最新发布的版本和 `main` 分支会收到安全修复。

## 范围

特别欢迎：

- 不知道主密码就能读到密码库内容的办法，无论是从数据库、备份文件，还是从锁定后的内存
- 密钥派生、加密、局域网配对和同步协议里的弱点
- 其他 App、网站或设备通过自动填充、剪贴板、同步拿到数据的办法

不在范围内：

- 设备已经被攻破（已 root、已越狱或有恶意软件），并且密码库正开着
- 用户自己导出的明文 CSV、JSON 文件
- `test/fixtures/` 和测试代码里的密钥、密码，它们是公开的测试数据

加密方式见 [README](README.zh-CN.md#安全设计)。
