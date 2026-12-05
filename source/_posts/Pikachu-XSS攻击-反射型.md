---
title: Pikachu XSS 攻击（反射型）
date: 2026-12-06 00:30:00
tags:
  - Pikachu
  - XSS
  - 反射型
  - Cookie
categories:
  - 网络渗透
  - Pikachu实验
  - XSS攻击
---

## 1. 先输入正常内容，找到输出的位置

输入：`kobi`

{% asset_img 01.png %}
*图 1　输入 kobi，URL 里能看到参数名是 message*

从 URL 里看，参数名是 `message`。

## 2. 提交带标签的内容，测试它是否被转义

HTML 代码：

```html
<b>hi</b>
```

{% asset_img 02.png %}
*图 2　输入 `<b>hi</b>` 之后*

`hi` 变为粗体，且标签消失了，说明 HTML 标签被转义了。

## 3. 让页面输出一个弹窗

HTML：

```html
<script>alert(1)</script>
```

尝试在输入框输入，发现代码被截断了。

直接修改 URL，让 `message=<script>alert(1)</script>`。

{% asset_img 03.png %}
*图 3　改 URL 之后弹出 alert*

出现弹窗。

## 4. 证明其危害性

```
message=<script>alert(document.cookie)</script>
```

{% asset_img 04.png %}
*图 4　弹窗吐出 PHPSESSID*

成功拿到对方的 cookie 值，拿到了对方的登录态。

## 5. 小结

payload 没存进服务器数据库，只是跟着这次 URL 走一遍、当场回显出来，关了页面就没了。所以攻击形态是：把带 payload 的链接发给受害者，骗他点开。

> 本文实验仅在自己的本地 Pikachu 靶场中进行。
