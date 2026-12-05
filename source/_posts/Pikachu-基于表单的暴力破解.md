---
title: Pikachu 基于表单的暴力破解
date: 2026-12-05 21:30:00
tags:
  - Pikachu
  - 暴力破解
  - Burp Intruder
  - 字典
categories:
  - 网络渗透
  - Pikachu实验
  - 暴力破解
---

## 1. 输入用户名 admin，密码随便填

用户名填 `admin`，密码随便填 `123`：

{% asset_img 01.png %}
*图 1　随便填一个密码试试*

说明这里确实能试密码。

## 2. 多次试错，无限制

同一个账号反复试，服务器既不锁定也不延迟 —— 这就是能被暴力破解的前提。

## 3. Burp → Proxy → HTTP history，右键 → Send to Intruder

{% asset_img 02.png %}
*图 2　请求被送进 Intruder*

可以看到三个字段 `username` / `password` / `submit` 都是明文。

## 4. 只改密码，重放攻击

Intruder → Positions 标签 → Attack type 保持 Sniper → 在请求正文里，用鼠标选中 `112233` → 点 **Add §**。

只给密码位置加上 § 标记，等于告诉 Intruder「只有这一段要换」，其余原样重放。

## 5. 装字典，Start attack

Paste：

```text
123456
000000
abc123
admin
password
12345678
qwerty
111111
123123
654321
```

Start attack：

{% asset_img 03.png %}
*图 3　按响应长度找命中行*

第二行长度明显区别于其他行，很有可能是密码。

验证：

{% asset_img 04.png %}
*图 4　用找到的密码登录*

登录成功。

> 本文实验仅在自己的本地 Pikachu 靶场中进行。
