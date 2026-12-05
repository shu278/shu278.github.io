---
title: Pikachu 不安全文件上传（getimagesize）
date: 2026-12-05 21:00:00
tags:
  - Pikachu
  - 文件上传
  - 图片马
  - getimagesize
categories:
  - 网络渗透
  - Pikachu实验
  - 不安全文件上传
---

## 1. 上传正常 jpg 图片

{% asset_img 01.png %}
*图 1　选一张正常的 jpg*

{% asset_img 02.png %}
*图 2　上传后的回显*

显示文件路径，但文件名是随机串且后缀强制为 jpg，`/uploads` 中有新增文件，说明成功发送到服务器了。

## 2. 写探针文件试探

```php
<?php echo "PROBE_OK"; ?>
```

{% asset_img 03.png %}
*图 3　探针被拒绝*

服务器检查文件，检查文件的后缀名。

## 3. 判断服务器的检查方式

服务器检查文件时可以看到：文件名，类型声明，文件内容本身，文件大小。

**只改类型声明**：文件名 `probe.jpg`，Burp 中只改 `Content-Type`：`application/octet-stream` → `image/jpeg`。

> `/uploads` 中无新增文件。

**只改文件内容**：文件名 `probe.jpg`，文件类型浏览器自动识别为 `image/jpeg`，内容是纯 PHP 代码的字符，而不是图片 jpg 标志文件头（`FF D8 FF E0`）。

### 3.1 造文件

记事本新建，写这一行：

```php
<?php echo "PROBE_OK"; ?>
```

文件名写 `probe.jpg`（带引号写 `"probe.jpg"`），保存类型选「所有文件」，编码选 ANSI。

### 3.2 上传

{% asset_img 04.png %}
*图 4　上传纯 PHP 内容的 probe.jpg*

`/uploads` 中无新增文件，上传不成功。

### 3.3 只改大小

用手机拍的照片（11.4 MB，11,959,348 字节）：

{% asset_img 05.png %}
*图 5　上传一张 11 MB 的大图*

`/uploads` 中无新增文件，上传不成功。

### 3.4 把 PHP 代码拼接到真正的图片中

```
out.jpg 的字节 = real.jpg 的全部字节 + probe.php 的全部字节
```

把 `real.jpg`、`probe.php` 放在同一个文件夹，进那个文件夹，点最上面的地址栏 → 输入 `cmd` → 回车 → 执行：

```bat
copy /b real.jpg + probe.php out.jpg
```

`/b` 是 binary 模式，按字节拼接，不做文本换行转换——否则图片头会被人为改动。

记事本打开，查看最后一行：

{% asset_img 06.png %}
*图 6　图尾多出了 PHP 代码*

上传：

{% asset_img 07.png %}
*图 7　图片马上传成功*

上传成功。

### 3.5 访问

```
http://127.0.0.1/pikachu/vul/unsafeupload/uploads/2026/12/05/2468336b13b6793c0d2977371608.jpg
```

正常显示图片。`.jpg` 结尾的文件，服务器不会把它交给 PHP，服务器并没有执行 PHP 代码。

### 3.6 具体分析：两道限制

**① 命名权**：`uploadfunction.php:157` 用 `uniqid()` 加强制沿用合法后缀，上传的文件落地后名字是一串随机串 + `.jpg`，攻击者控制不了最终文件名。

**② 执行权分流**：nginx 的 `location ~ \.php$`，只有 `.php` 结尾的请求会被交给 php-cgi，其余请求原样返回字节。

① 让 ② 无法被利用。

{% asset_img 08.png %}
*图 8　随机文件名 + 强制 .jpg 后缀*

## 4. 总结

第三关通过后缀白名单、MIME、`getimagesize`、大小限制四层校验，可被「图片马」全部绕过，说明内容校验不构成有效防线；但服务器以 `uniqid()` 随机重命名且强制保留图片后缀，使文件无法被 nginx 交给 PHP 解析，上传链路在此终止。

> 本文实验仅在自己的本地 Pikachu 靶场中进行。
