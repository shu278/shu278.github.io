---
title: Pikachu 不安全文件上传（server check）
date: 2026-12-05 21:20:00
tags:
  - Pikachu
  - 文件上传
  - Burp Repeater
  - Content-Type
categories:
  - 网络渗透
  - Pikachu实验
  - 不安全文件上传
---

## 1. 建立基线，没提交文件之前

打开 F12：

{% asset_img 01.png %}
*图 1　还没提交表单时的请求*

`Request method` = `GET`，还没有提交表单。

## 2. 直接上传一个无害的 php 脚本试探 —— 探针脚本

{% asset_img 02.png %}
*图 2　上传探针脚本*

点击 F12 中的 `servercheck.php`：

{% asset_img 03.png %}
*图 3　探针被拒绝，但请求确实发出去了*

php 脚本不能被服务器执行，同时 `Request method` = `POST`，说明请求传到了服务器，是服务器在检查文件 —— 那么服务器是怎么检查文件的？

## 3. 用 Burp 拦截请求，判断服务器检查文件的方式

服务器检查文件时可以看到：文件名，类型声明，文件内容本身，文件大小。

用 Burp 拦截请求后，**控制单一变量**。

### 3.1 打开 Burp，进到靶场页面

点击 Proxy 中的 Open browser，在网页中输入：

```
http://127.0.0.1/pikachu/vul/unsafeupload/servercheck.php
```

### 3.2 抓包并送进 Repeater

在该网页中上传探针文件，Proxy → HTTP history 中抓到了那条 POST 的请求，右键 → Send to Repeater。

Repeater 的用法是「抓一次包，之后随便改、反复发」，正好用来做控制单一变量的实验设计。

进 Repeater 后依次做三组：

**第一组：建立基线**，直接 Send，Response 中搜索 `notice`：

{% asset_img 04.png %}
*图 4　基线的响应*

**第二组：只改文件名（后缀）：**

{% asset_img 05.png %}
*图 5　只改后缀*

**第三组：只改类型声明：**

{% asset_img 06.png %}
*图 6　只改 Content-Type*

### 3.3 三组结果对照

三组实验后，只剩下了 `probe_b.php` 文件：

{% asset_img 07.png %}
*图 7　uploads 目录里只剩一个文件*

另外两个文件（`Content-Type: application/octet-stream`）都被丢掉了，只剩下第三个（`Content-Type` 改成了 `image/jpeg`）。

**==》服务器只看客户端 POST 文件的 `Content-Type`。**

验证：访问

```
http://127.0.0.1/pikachu/vul/unsafeupload/uploads/probe_b.php
```

{% asset_img 08.png %}
*图 8　文件能访问，但代码没被执行*

## 4. 分析源码

{% asset_img 09.png %}
*图 9　服务端只判断文件类型*

服务器只对文件的类型做判断。

## 5. 总结

漏洞仍然是「任意文件上传」（服务端零校验 + 原名落地 + 目录可访问），只是多了一道检查：文件类型。

> 本文实验仅在自己的本地 Pikachu 靶场中进行。
