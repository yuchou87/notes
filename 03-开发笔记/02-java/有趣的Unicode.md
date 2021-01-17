# 有趣的 Unicode

## 1. 编码(Encode)和解码(Decode)

在深入研究 Unicode 之前，首先让我们了解术语-编码和解码。假设我们以 mpeg 格式捕获视频，相机中的编码器将像素编码为字节，然后在播放时，解码器将字节转换为像素。创建文本文件时，将执行类似的过程。例如，当在文本编辑器中键入字母 H 时，操作系统会将按键编码为字节 0x48，并将其传递给编辑器。编辑器将字节保存在缓冲区中，然后传递给窗口系统，窗口系统将字节 0x48 解码并显示为 H。保存文件时，0x48 进入文件。

简而言之，编码器将诸如像素，音频流或字符之类的项目转换为二进制字节，而解码器将字节转换回原始格式。

## 2. Java 字符串的编码和解码

### 2.1 使用 Java 编码字符串

```java
public class StringEncoder {

    public static void main(String[] args) {
        String str = "Hello";
        byte[] bytes = str.getBytes(StandardCharsets.US_ASCII);
        printBytes(bytes);
    }

    public static void printBytes(byte[] a) {
        StringBuilder sb = new StringBuilder();
        for (byte b : a) {
            sb.append(String.format("x%02x ", b));
        }
        System.out.println(sb);
    }
}

```

> 该`String.getBytes()`方法使用 US_ASCII 字符集将字符串编码为字节（二进制），并`printBytes()`以十六进制格式输出字节。十六进制输出`0x48 0x65 0x6c 0x6c 0x6f`是`Hello`ASCII 形式的字符串形式的二进制。

### 2.2 使用 Java 解码字节码

```java
public class StringDecoder {

    public static void main(String[] args) {
        byte[] bytes = {0x48, 0x65, 0x6c, 0x6c, 0x6f};
        String str = new String(bytes, StandardCharsets.US_ASCII);
        System.out.println(str);
    }

    public static void printBytes(byte[] a) {
        StringBuilder sb = new StringBuilder();
        for (byte b : a) {
            sb.append(String.format("x%02x ", b));
        }
        System.out.println(sb);
    }
}
```

> 在这里，我们解码填充`0x48 0x65 0x6c 0x6c 0x6f`为新字符串的字节数组。String 类使用 US_ASCII 字符集解码字节，显示为`Hello`。
>
> 我们可以省略参数`StandardCharsets.US_ASCII`在`new String(bytes)`和 `str.getBytes()`。结果与 Java 的默认字符集 UTF-8 相同，该字符集在英语字母当中和 US_ASCII 使用相同的十六进制值。
>
> ASCII 编码方案非常简单，其中每个字符都映射到一个字节，例如，H 编码为 0x48，e 编码为 0x65，依此类推。它可以处理英文字符集，数字和控制字符（例如退格键，回车符等），但不能处理许多西方或亚洲语言字符等。

## 3. 中文 "你好" 编码和解码

### 3.1 UTF-8

```java
public class StringEncoder {

    public static void main(String[] args) {

    // encode
    String str = "你";
    byte[] bytes = str.getBytes(StandardCharsets.UTF_8);
    printBytes(bytes);      // xe4 xbd xa0  (3 bytes)

    // decode
    String decodedStr = new String(bytes, StandardCharsets.UTF_8);
    System.out.println(decodedStr);    // 你

    }

    public static void printBytes(byte[] a) {
        StringBuilder sb = new StringBuilder();
        for (byte b : a) {
            sb.append(String.format("x%02x ", b));
        }
        System.out.println(sb);
    }
}
```

> 使用 UTF-8 字符集对字符 `你`进行编码，将返回 3 个字节的数组`xe4 xbd xa0`，解码后将返回`你`

### 3.2 UTF-16

```java
public class StringEncoder {

    public static void main(String[] args) {

    // encode
    String str = "你";
    byte[] bytes = str.getBytes(StandardCharsets.UTF_16);
    printBytes(bytes);      // xfe xff x4f x60  (4 bytes)

    // decode
    String decodedStr = new String(bytes, StandardCharsets.UTF_16);
    System.out.println(decodedStr);    // 你

    }

    public static void printBytes(byte[] a) {
        StringBuilder sb = new StringBuilder();
        for (byte b : a) {
            sb.append(String.format("x%02x ", b));
        }
        System.out.println(sb);
    }
}
```

> 使用 UTF-16 字符集对字符 `你`进行编码，将返回 4 个字节的数组`xfe xff x4f x60`，而 UTF-8 则将其编码为 3 个字节的
>
> 如使用 US_ASCII 解码 `你`，将返回一个字节`x3f`。因为 ASCII 是单个字节的编码方案，不能处理英语字符以外的字符。

```java
public class StringEncoder {

    public static void main(String[] args) {
        String str = "你";
        byte[] bytes = str.getBytes(StandardCharsets.US_ASCII);
        printBytes(bytes);    //x3f
    }

    public static void printBytes(byte[] a) {
        StringBuilder sb = new StringBuilder();
        for (byte b : a) {
            sb.append(String.format("x%02x ", b));
        }
        System.out.println(sb);
    }
}
```

## 4. Unicode 简介

Unicode 是能够代表大多数书写系统的编码字符集（或简称字符集）。Unicode 的最新版本包含约 138,000 个字符，涵盖 150 种现代和历史性语言和脚本，以及符号集和表情符号。下表显示了如何用 Unicode 表示不同语言的某些字符。

| Character | Code Point | UTF_8    | UTF_16 | Language |
| --------- | ---------- | -------- | ------ | -------- |
| a         | U+0061     | 61       | 00 61  | English  |
| Z         | U+005A     | 5a       | 00 5a  | English  |
| â         | U+00E2     | c3 a2    | 00 e2  | Latin    |
| Δ         | U+0394     | ce 94    | 03 94  | Latin    |
| ع         | U+0639     | d8 b9    | 06 39  | Arabic   |
| 你        | U+4F60     | e4 bd a0 | 4f 60  | Chinese  |
| 好        | U+597D     | e5 a5 bd | 59 7d  | Chinese  |
| ಡ         | U+0CA1     | e0 b2 a1 | 0c a1  | Kannada  |
| ತ         | U+0CA4     | e0 b2 a4 | 0c a4  | Kannada  |

每个字符或符号由唯一的代码点表示。Unicode 有 1,112,064 个代码点，目前定义了其中的 138,000 个。Unicode 代码点表示为 U + xxxx，其中 U 表示它为 Unicode。该`String.codePointAt(int index)`方法返回字符的代码点。

```java

public class StringEncoder {

    public static void main(String[] args) {
      String str = "你";
      int codePoint = str.codePointAt(0);
      System.out.format("U+%04X", codePoint);

      // 输出 code point - U+4F60
    }
}
```

### 4.1 UTF-8

UTF-8（8 位 Unicode 转换格式）是一种可变宽度的字符编码，能够使用 1-4 个 8 位字节对所有有效的 Unicode 代码点进行编码。在上表中，我们可以看到，对于 UTF-8，编码字节的长度在 1 到 3 个字节之间变化。大多数网页使用 UTF-8。

Unicode 的前 128 个字符与 ASCII 一对一对应，使用具有与 ASCII 相同的二进制值的单个字节进行编码。有效的 ASCII 文本也是有效的 UTF-8 编码的 Unicode。

### 4.2 UTF-16

UTF-16（16 位 Unicode 转换格式）是另一种能够处理 Unicode 字符集的所有字符的编码方案。编码是可变长度的，因为代码点是用一个或两个 16 位代码单元编码的（即最小 2 个字节，最大 4 个字节）。

许多系统（例如 Windows，Java 和 JavaScript）内部都使用 UTF-16。它还经常用于纯文本和 Windows 上的文字处理数据文件，但很少用于 Unix / Linux 或 macOS 上的文件。

Java 内部使用 UTF-16。从 Java 9 开始，为了减少 String 对象占用的内存，它根据字符串的内容使用 ISO-8859-1 / Latin-1（每个字符一个字节）或 UTF-16（每个字符两个字节）。

但是，请勿将内部字符集与 Java 默认字符集 UTF-8 混淆。例如，字符串以 UTF-16 的形式存在于堆内存中，但是该方法`String.getBytes()`返回的字节编码为 UTF-8（默认字符集）。

#### 4.2.1 示例 - CharInfo

```java
import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;
import java.util.Scanner;

public class CharInfo {

    public static void main(String[] args) throws Exception {
        displayCharInfo("a Z â Δ 你 好 ಡ ತ ع");
    }

    public static void displayCharInfo(String str) {
        System.out.format("%12s\t%-10s\t%-10s\t%-20s%n", "Character",
                "Codepoint", "UTF_8", "UTF_16");
        try (Scanner s = new Scanner(str)) {
            while (s.hasNext()) {
                String ch = s.next();
                String codepoint = getCodepoint(ch);
                byte[] u8 = encode(ch, StandardCharsets.UTF_8);
                String u8Hex = bytesToHex(u8);
                // Java prefixes two bytes (fe ff) to fixed length (4 bytes)
                byte[] u16 = encode(ch, StandardCharsets.UTF_16);
                String u16Hex = bytesToHex(u16);
                System.out.format("\t%s\t%-10s\t%-10s\t%-20s%n", ch, codepoint,
                        u8Hex, u16Hex);
            }
        }
    }

    private static byte[] encode(String data, Charset charset) {
        return data.getBytes(charset);
    }

    private static String getCodepoint(String ch) {
        return String.format("U+%04X", ch.codePointAt(0));
    }

    private static String bytesToHex(byte[] bytes) {
        StringBuilder sb = new StringBuilder();
        for (byte b : bytes) {
            sb.append(String.format("%02x ", b));
        }
        return sb.toString();
    }
}
```

### 4.3 总结

- 字符集是字符的集合。数字，字母和汉字是字符集的示例。
- 编码字符集是一个字符集，其中每个字符都有一个分配的 int 值。Unicode，US-ASCII 和 ISO-8859-1 是编码字符集的示例。
- 代码点是分配给编码字符集中的字符的整数。
- 字符编码在编码字符集的代码点和字节序列之间映射。一个编码字符集可以具有一种或多种字符编码。例如，ASCII 具有一种编码方案，而 Unicode 具有多种编码方案-UTF-8，UTF-16，UTF_16BE，UTF_16LE 等。

## 5. Java IO

### 5.1 默认编码解码（UTF-8）

使用字符流 IO 类`Reader`，并`Writer`在处理文本和文本文件。如前所述，Java 平台的默认字符集为 UTF-8，使用 Writer 类编写的文本以 UTF-8 编码，而 Reader 类则以 UTF-8 读取文本。

使用 java.io 包，我们可以使用默认字符集编写和读取文本文件，如下所示。

```java
class DemoTest {

    @Test
    public void myDemoTest() {
        String str = "a Z â Δ 你 好 ಡ ತ ع";
        File file = new File("x-utf8.txt");

        // 默认字符集（UTF-8）写文件
        try (BufferedWriter out = new BufferedWriter(new FileWriter(file))) {
            out.write(str);
        } catch (IOException e) {
            e.printStackTrace();
        }

        // 默认字符集（UTF-8）读文件
        try (BufferedReader in = new BufferedReader(new FileReader(file))) {
            String line;
            while ((line = in.readLine()) != null) {
                System.out.println(line);
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

### 5.2 非默认编码解码（UTF-16）

要以非默认字符集编码/解码，请使用面向字节的类，并使用网桥类将其转换为面向字符的类。例如，要将文件读取为原始字节，请使用，`FileInputStream`并将其包装为`InputStreamReader`，该桥可以将字节编码为指定字符集中的 char。同样，对于输出，请使用`OutputStreamWriter`（桥）和`FileOutputWriter`（字节输出）

```java
    // read in UTF_16LE
    InputStream byteInStream = new FileInputStream(file);
    Reader encodedCharStream =
        new InputStreamReader(byteInStream, StandardCharsets.UTF_16LE);

    // write in UTF_16LE
    OutputStream byteOutStream = new FileOutputStream(file);
    Writer decodedCharStream =
        new OutputStreamWriter(byteOutStream, StandardCharsets.UTF_16LE);
```

#### 5.2.1 示例

```java
class DemoTest {

    @Test
    public void myDemoTest() {
        String str = "a Z â Δ 你 好 ಡ ತ ع";
        Charset charset = StandardCharsets.UTF_16BE;
        File file = new File("x-utf16be.txt");

        // 使用字符集（UTF-16be）写文件
        try (BufferedWriter out = new BufferedWriter(new OutputStreamWriter(new FileOutputStream(file), charset))) {
            out.write(str);
        } catch (IOException e) {
            e.printStackTrace();
        }

        // 使用字符集（UTF-16be）读文件
        try (BufferedReader in = new BufferedReader(new InputStreamReader(new FileInputStream(file), charset))) {
            String line;
            while ((line = in.readLine()) != null) {
                System.out.println(line);
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

## 6. 转码

代码转换是从一种编码到另一种编码（例如 UTF-8 到 UTF-16）的直接数模转换。我们经常会在视频，音频和图像文件中遇到转码，但很少遇到文本文件。

想象一下，我们通过 CP-1252（Windows-1252）或 ISO 8859-1 编码的网络接收到字节流，并希望将其保存为 UTF 8 文本文件。

有几个选项可以将一个字符集转码为另一个字符集。将其转码为使用 String 类的最简单方法。

```java
    String str = new String(bytes, StandardCharsets.ISO_8859_1);
    byte[] toBytes = str.getBytes(StandardCharsets.UTF_8);
```

虽然这相当快，但是当我们处理大量字节时，当堆内存分配给多个大字符串时，它会受到影响。更好的选择是使用 java.io 类，如下所示：

![io转换](https://www.codetab.org/post/java-unicode-basics/media/transcode-io.png)

### 6.1 示例 1 - Transcode

```java
import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.Reader;
import java.io.Writer;
import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

public class Transcode {

    private static long time;

    public static void main(String[] args) throws IOException {

        String str = new String("aZâΔ你好ಡತع");

        // create a big file
        Path path = Paths.get("x-utf16.txt");
        long fileSize =
                createBigFile(path, str, StandardCharsets.UTF_16, 1000 * 1000);

        // create a big array
        byte[] bigArray =
                createBigArray(str, StandardCharsets.UTF_16, 1000 * 1000);

        // convert file from UTF-16 to UTF-8
        markTime("start transcode");
        Path toPath = Paths.get("x-utf8.txt");
        transcodeFile(path, toPath, StandardCharsets.UTF_16,
                StandardCharsets.UTF_8);
        markTime(String.format("Java.IO, converted %s to %s size %d bytes",
                path, toPath, fileSize));

        byte[] convertedBytes = transcodeBytesAsString(bigArray,
                StandardCharsets.UTF_16, StandardCharsets.UTF_8);
        markTime(String.format("String encode and decode, converted %d bytes",
                convertedBytes.length));

        convertedBytes = transcodeBytesAsStreams(bigArray,
                StandardCharsets.UTF_16, StandardCharsets.UTF_8);
        markTime(String.format("Java.IO encode and decode, converted %d bytes",
                convertedBytes.length));
    }

    private static void transcodeFile(Path srcFile, Path dstFile,
            Charset fromCs, Charset toCs) throws IOException {
        try (BufferedReader in = Files.newBufferedReader(srcFile, fromCs);
                BufferedWriter out = Files.newBufferedWriter(dstFile, toCs);) {
            char[] buf = new char[10];
            int c;
            while ((c = in.read(buf)) > 0) {
                out.write(buf, 0, c);
            }
        }
    }

    private static byte[] transcodeBytesAsString(byte[] bytes, Charset fromCs,
            Charset toCs) {
        String str = new String(bytes, fromCs);
        byte[] toBytes = str.getBytes(toCs);
        return toBytes;
    }

    private static byte[] transcodeBytesAsStreams(byte[] bytes, Charset fromCs,
            Charset toCs) throws IOException {
        ByteArrayOutputStream boa = new ByteArrayOutputStream();
        try (Reader in = new BufferedReader(
                new InputStreamReader(new ByteArrayInputStream(bytes), fromCs));
                Writer out =
                        new BufferedWriter(new OutputStreamWriter(boa, toCs))) {
            char[] buf = new char[20];
            int c;
            while ((c = in.read(buf)) > 0) {
                out.write(buf, 0, c);
            }
        }
        return boa.toByteArray();
    }

    private static long createBigFile(Path path, String str, Charset charset,
            int repeat) throws IOException {
        try (Writer out = Files.newBufferedWriter(path, charset)) {
            for (int i = 0; i < repeat; i++) {
                out.write(str);
            }
        }
        return Files.size(path);
    }

    public static byte[] createBigArray(String str, Charset charset, int repeat)
            throws IOException {
        byte[] bytes = str.getBytes(charset);
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        for (int c = 0; c < repeat; c++) {
            out.write(bytes);
        }
        return out.toByteArray();
    }

    private static void markTime(String msg) {
        if (time == 0) {
            System.out.println(msg);
            time = System.currentTimeMillis();
        } else {
            long eTime = System.currentTimeMillis();
            System.out.printf("%s: %d ms %n", msg, (eTime - time));
            time = eTime;
        }
    }
}
```

### 6.2 示例 2 - CharServer

#### 6.2.1 CharServer

```java
import java.io.IOException;
import java.io.OutputStream;
import java.net.ServerSocket;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

/*
 * Run CharServer on a terminal and then CharSocket on another
 *
 * Bytes are encoded as UTF-16LE and pushed to socket output stream
 */
public class CharServer {

    public static void main(String[] args) throws IOException {

        String str = "a Z â Δ 你 好 ಡ ತ ع";

        try (ServerSocket serverSoc = new ServerSocket(9999)) {
            System.out.printf("server started at: %s%n",
                    serverSoc.getLocalSocketAddress());
            while (true) {
                System.out.println("Waiting for connection");
                try (Socket soc = serverSoc.accept();
                        OutputStream os = soc.getOutputStream()) {
                    byte[] bytes = str.getBytes(StandardCharsets.UTF_16LE);
                    os.write(bytes);
                    System.out.printf("connected and wrote %d bytes%n",
                            bytes.length);
                }
                System.out.println("connection closed");
            }
        }
    }
}
```

#### 6.2.2 CharSocket

```java
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.Reader;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

/*
 * Run CharServer on a terminal and then CharSocket on another
 *
 * Bytes read from socket input stream is encoded to UTF-16LE with
 * InputStreamReader. Chars are read from reader and new string is created using
 * count as limit otherwise string may contain extra chars.
 *
 */
public class CharSocket {

    public static void main(String[] args) throws IOException {
        CharSocket charSocket = new CharSocket();
        charSocket.start();
    }

    public void start() throws IOException {

        try (Socket soc = new Socket("localhost", 9999);
                Reader in = new InputStreamReader(soc.getInputStream(),
                        StandardCharsets.UTF_16LE)) {
            char[] chars = new char[11];
            int count;
            while ((count = in.read(chars)) > 0) {
                System.out.print(new String(chars, 0, count));
            }
        }

    }
}
```

## 7. Linux 终端使用 Unicode

> Linux 终端可以显示 ASCII 和 UTF-8 文件，但不能显示 UTF-16

```bash
# create a text file from encoded bytes
$ echo -n -e '\xce\x94' > delta-8.txt
$ echo -n -e '\xfe\xff\x03\x94' > delta-16.txt
$ echo -n -e '\xe4\xbd\xa0\x20\xe5\xa5\xbd' > nihou-8.txt
$ echo -n -e '\xfe\xff\x4f\x60\xfe\xff\x20\x59\x7d' > nihou-16.txt

# debug a text file as hex
$ hd nihou-16.txt

00000000  fe ff 4f 60 fe ff 20 59 7d  |..O`.. Y}|
00000009

# know file encoding scheme
$ file -i *.txt

delta-16.txt: text/plain; charset=utf-16be
delta-8.txt:  text/plain; charset=utf-8
nihou-16.txt: text/plain; charset=utf-16be
nihou-8.txt:  text/plain; charset=utf-8

# transcode from UTF 8 to UTF 16LE
$ iconv -f UTF8 -t UTF16LE < nihou-8.txt > nihou-16le.txt

# list encoding schemes
$ iconv -l

# read a file in default charset
$ gedit nihou-8.txt
# non-default
$ gedit --encoding UTF-16LE nihou-16le.txt
```

## 8. 参考资料

[Fun with Unicode in Java](https://www.codetab.org/post/java-unicode-basics/)

[Unicode](http://www.unicode.org/versions/Unicode13.0.0/)
