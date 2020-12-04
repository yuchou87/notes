# Java 开发笔记

## 1. 安装

### 1.1 Oracle JDK 安装

```bash
sudo apt install software-properties-common
sudo apt-key adv --keyserver keyserver.ubuntu.com --recv-keys EA8CACC073C3DB2A
sudo add-apt-repository ppa:linuxuprising/java
sudo apt update

wget https://code.aliyun.com/kar/ojdk11-11.0.8/raw/9ae80f713d9f68ad0db7981198134fc89ce78f2c/jdk-11.0.8_linux-x64_bin.tar.gz
sudo cp jdk-11.0.8_linux-x64_bin.tar.gz /var/cache/oracle-jdk11-installer-local/
sudo apt install oracle-java11-installer-local

sudo update-alternatives --config java
sudo update-alternatives --config javac
sudo update-alternatives --config keytool
sudo update-alternatives --config javadoc
sudo update-alternatives --config jarsigner
java -version
```

### 1.2 Maven 安装

> [maven 官方文档](https://maven.apache.org/guides/getting-started/maven-in-five-minutes.html)

```bash
wget https://mirror.bit.edu.cn/apache/maven/maven-3/3.6.3/binaries/apache-maven-3.6.3-bin.zip
unzip apache-maven-3.6.3-bin.zip

export JAVA_HOME="/usr/lib/jvm/java-11-oracle/"
export M2_HOME="/home/yuchou/apache-maven-3.6.3"
export PATH="$M2_HOME/bin:$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
mvn -version
```

### 1.3 Gradle 快速入门

> [参考资料](https://docs.gradle.org/current/samples/sample_building_java_applications_multi_project.html)

#### 1.3.1 安装

```bash
wget https://downloads.gradle-dn.com/distributions/gradle-6.7-bin.zip

mkdir /opt/gradle
unzip -d /opt/gradle gradle-6.7-bin.zip
ls /opt/gradle/gradle-6.7

export PATH=$PATH:/opt/gradle/gradle-6.7/bin

gradle -v
```

#### 1.3.2 创建项目

```bash
mkdir ck-demo
cd ck-demo
ck-demo

gradle init

Select type of project to generate:
  1: basic
  2: application
  3: library
  4: Gradle plugin
Enter selection (default: basic) [1..4] 2

Select implementation language:
  1: C++
  2: Groovy
  3: Java
  4: Kotlin
  5: Scala
  6: Swift
Enter selection (default: Java) [1..6] 3

Split functionality across multiple subprojects?:
  1: no - only one application project
  2: yes - application and library projects
Enter selection (default: no - only one application project) [1..2] 1

Select build script DSL:
  1: Groovy
  2: Kotlin
Enter selection (default: Groovy) [1..2] 1

Select test framework:
  1: JUnit 4
  2: TestNG
  3: Spock
  4: JUnit Jupiter
Enter selection (default: JUnit 4) [1..4] 4

Project name (default: ck-demo):
Source package (default: ck.demo):

> Task :init
Get more help with your project: https://docs.gradle.org/6.7/samples/sample_building_java_applications.html

BUILD SUCCESSFUL in 1m 4s
2 actionable tasks: 2 executed
```

#### 1.3.3 添加依赖（build.gradle）

```groovy
plugins {
    // Apply the application plugin to add support for building a CLI application in Java.
    id 'application'
}

repositories {
    // Use JCenter for resolving dependencies.
    jcenter()
}

dependencies {
    // Use JUnit Jupiter API for testing.
    testImplementation 'org.junit.jupiter:junit-jupiter-api:5.6.2'

    // Use JUnit Jupiter Engine for testing.
    testRuntimeOnly 'org.junit.jupiter:junit-jupiter-engine'

    // This dependency is used by the application.
    implementation 'com.google.guava:guava:29.0-jre'

    compile 'ru.yandex.clickhouse:clickhouse-jdbc:0.2.4'
}

application {
    // Define the main class for the application.
    mainClass = 'ck.demo.App'
}

tasks.named('test') {
    // Use junit platform for unit tests.
    useJUnitPlatform()
}
```

#### 1.3.4 Db.java

```java
package ck.demo;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import ru.yandex.clickhouse.ClickHouseConnection;
import ru.yandex.clickhouse.ClickHouseDataSource;
import ru.yandex.clickhouse.ClickHouseStatement;
import ru.yandex.clickhouse.settings.ClickHouseProperties;

public class Db {
  private ClickHouseConnection connection;
  private ClickHouseStatement statement;

  public ResultSet initDB() throws Exception {
    ClickHouseProperties properties = new ClickHouseProperties();
    properties.setDecompress(true);
    properties.setCompress(true);
    connection = new ClickHouseDataSource("jdbc:clickhouse://10.0.0.5:8123", properties).getConnection();
    statement = connection.createStatement();
    connection.createStatement().execute("CREATE DATABASE IF NOT EXISTS test");
    connection.createStatement().execute("DROP TABLE IF EXISTS test.writer");
    connection.createStatement().execute("CREATE TABLE test.writer (id Int32, name String) ENGINE = Log");

    PreparedStatement statement = connection.prepareStatement("INSERT INTO test.writer (id, name) VALUES (?, ?)");
    statement.setInt(1, 1);
    statement.setString(2, "yuchou");
    statement.execute();
    return null;
  }

  public ResultSet testQuery() throws SQLException {
    return statement.executeQuery("SELECT * FROM test.writer");
  }
}

```

#### 1.3.5 App.java

```java
package ck.demo;

public class App {

    public static void main(String[] args) throws Exception {
        Db db = new Db();
        db.initDB();
        try (ResultSet rs = db.testQuery()) {
            while (rs.next()) {
                long id = rs.getLong("id");
                String name = rs.getString("name");
                System.out.printf("[%d] Hi, %s", id, name);
            }
        }
    }
}
```

#### 1.3.6 运行

```bash
# 执行单元测试
./gradlew test

# 运行
./gradlew run

# 调试运行
./gradlew run --debug
```

## 2. Jmeter 二次开发

> [基础包 ApacheJMeter_core](https://mvnrepository.com/artifact/org.apache.jmeter/ApacheJMeter_core)
>
> [基础包 ApacheJMeter_java](https://mvnrepository.com/artifact/org.apache.jmeter/ApacheJMeter_java)

```xml
    <!-- https://mvnrepository.com/artifact/org.apache.jmeter/ApacheJMeter_java -->
    <dependency>
        <groupId>org.apache.jmeter</groupId>
        <artifactId>ApacheJMeter_java</artifactId>
        <version>5.3</version>
    </dependency>
    <!-- https://mvnrepository.com/artifact/org.apache.jmeter/ApacheJMeter_core -->
    <dependency>
        <groupId>org.apache.jmeter</groupId>
        <artifactId>ApacheJMeter_core</artifactId>
        <version>5.3</version>
    </dependency>
```

### 2.1 简单示例

#### 2.1.1 创建 hello 项目

```bash
# for linux
mvn archetype:generate -DgroupId=com.yuchou.hello -DartifactId=hello -DarchetypeArtifactId=maven-archetype-quickstart -DarchetypeVersion=1.4 -DinteractiveMode=false

# for windows
mvn archetype:generate "-DgroupId=com.yuchou.hello" "-DartifactId=hello" "-DarchetypeArtifactId=maven-archetype-quickstart" "-DarchetypeVersion=1.4" "-DinteractiveMode=false"
```

#### 2.1.2 App.java

```java
package com.yuchou.hello;

import org.apache.jmeter.protocol.java.sampler.AbstractJavaSamplerClient;
import org.apache.jmeter.protocol.java.sampler.JavaSamplerContext;
import org.apache.jmeter.samplers.SampleResult;

public class App extends AbstractJavaSamplerClient {

    @Override
    public SampleResult runTest(JavaSamplerContext context) {
        System.out.println("hello jmeter!");
        return null;
    }

}
```

#### 2.1.3 打包

```bash
mvn package
```

#### 2.1.4 安装

```bash
# 1. 编译出来的jar包放到jmeter的 C:\apache-jmeter-5.3\lib\ext

# 2. 创建一个线程组，选择 Sampler -> Java Request -> Run

# 3. 检查控制台显示 hello jmeter
```

### 2.2 插件开发示例

```java
package com.mycompany.app;

import java.io.IOException;
import java.io.InputStream;
import java.net.MalformedURLException;
import java.net.URL;
import java.net.URLConnection;

import org.apache.jmeter.config.Arguments;
import org.apache.jmeter.protocol.java.sampler.JavaSamplerClient;
import org.apache.jmeter.protocol.java.sampler.JavaSamplerContext;
import org.apache.jmeter.samplers.SampleResult;

public class App implements JavaSamplerClient {

    private static final String URLNAME = "URL";
    private static final String DEFAULTURL = "http://www.baidu.com";

    private String inputURL;
    private String resultDATA;

    // 初始化方法
    @Override
    public void setupTest(JavaSamplerContext context) {
        inputURL = context.getParameter(URLNAME, DEFAULTURL);
        System.out.println(inputURL);
    }

    // 实现具体功能逻辑的方法
    @Override
    public SampleResult runTest(JavaSamplerContext context) {
        SampleResult result = new SampleResult();
        StringBuffer sb = new StringBuffer();

        try {
            URL url = new URL(inputURL);
            URLConnection conn = url.openConnection();
            byte[] buffer = new byte[1024];
            int len;

            // 标记事务的开始
            result.sampleStart();

            InputStream in = conn.getInputStream();
            while ((len = in.read(buffer)) != -1) {
                resultDATA = new String(buffer, "UTF-8");
                sb.append(resultDATA);
            }
        } catch (MalformedURLException e) {
            e.printStackTrace();
        } catch (IOException e) {
            e.printStackTrace();
        }

        // resultDATA = "test result";
        // 设置响应结果为成功
        resultDATA = sb.toString();
        result.setSuccessful(true);
        result.setSampleLabel("result");
        result.setResponseData(resultDATA, null);
        result.setDataType(SampleResult.TEXT);
        return result;
    }

    // 销毁方法
    @Override
    public void teardownTest(JavaSamplerContext context) {

    }

    // 决定jmeter当中要显示哪些属性
    @Override
    public Arguments getDefaultParameters() {
        Arguments arguments = new Arguments();
        arguments.addArgument(URLNAME, DEFAULTURL);
        return arguments;
    }
}

```

### 2.3 自定义函数开发

```xml
<!-- https://mvnrepository.com/artifact/org.apache.jmeter/ApacheJMeter_functions -->
<dependency>
    <groupId>org.apache.jmeter</groupId>
    <artifactId>ApacheJMeter_functions</artifactId>
    <version>5.3</version>
</dependency>

```

```java
package com.mycompany.app;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

import org.apache.jmeter.engine.util.CompoundVariable;
import org.apache.jmeter.functions.AbstractFunction;
import org.apache.jmeter.functions.InvalidVariableException;
import org.apache.jmeter.samplers.SampleResult;
import org.apache.jmeter.samplers.Sampler;
import org.apache.jmeter.util.JMeterUtils;

public class App extends AbstractFunction {
    private static final List<String> DESC = new ArrayList<>();
    private static final String KEY = "__MyDemoPlus";
    private static final int MIN_PARAMETER_COUNT = 2;

    static {
        DESC.add(JMeterUtils.getResString("input_param_1"));
        DESC.add(JMeterUtils.getResString("input_param_2"));
    }

    private Object[] values;
    private CompoundVariable first, second;

    // 功能名称
    @Override
    public String getReferenceKey() {
        return KEY;
    }

    // 功能描述，参数描述
    @Override
    public List<String> getArgumentDesc() {
        return DESC;
    }

    // 执行方法
    @Override
    public String execute(SampleResult previousResult, Sampler currentSampler) throws InvalidVariableException {
        first = (CompoundVariable) values[0];
        System.out.println("第一个参数是" + first);
        second = (CompoundVariable) values[1];
        System.out.println("第一个参数是" + second);

        int count = Integer.parseInt(first.execute().trim()) + Integer.parseInt(second.execute().trim());
        return String.valueOf(count);
    }

    // 设置参数，接收用户传递的参数
    @Override
    public void setParameters(Collection<CompoundVariable> parameters) throws InvalidVariableException {
        checkMinParameterCount(parameters, MIN_PARAMETER_COUNT);
        values = parameters.toArray();
    }
}
```

## 3. Spring boot 开发

> [Spring Initializr](https://start.spring.io/)

### 3.1 快速入门

#### 3.1.1 创建项目

```bash
mvn archetype:generate -DgroupId=com.yuchou.hellosprint -DartifactId=hellosprint -DarchetypeArtifactId=maven-archetype-quickstart -DarchetypeVersion=1.4 -DinteractiveMode=false
```

#### 3.1.2 添加依赖 pom.xml

```xml
<?xml version="1.0" encoding="UTF-8"?>

<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>com.yuchou.hellosprint</groupId>
    <artifactId>hellosprint</artifactId>
    <version>1.0-SNAPSHOT</version>

    <name>hellosprint</name>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>2.4.0</version>
    </parent>
    <dependencies>
        <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
        <version>2.4.0</version>
        </dependency>
    </dependencies>

    <build>
    <plugins>
    <!-- 配置maven 打包可执行jar -->
        <plugin>
            <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-maven-plugin</artifactId>
        </plugin>
    </plugins>
</build>
</project>
```

#### 3.1.3 App.java

```java
package com.yuchou.hellosprint;

import org.springframework.boot.*;
import org.springframework.boot.autoconfigure.*;
import org.springframework.web.bind.annotation.*;

@RestController             // 告诉Spring将结果字符串直接呈现给调用者
@EnableAutoConfiguration    // 告诉Spring根据你添加的jar依赖关系配置Spring
public class App {

    // 路由注册
    @RequestMapping("/")
    String home() {
        return "Hello, World!";
    }

    public static void main(String[] args) throws Exception {
        SpringApplication.run(App.class, args);
    }
}

```

#### 3.1.4 运行

```bash
# 直接运行
mvn spring-boot:run

# 打包运行，需要安装相关插件（如Spring Boot Maven）
java -jar target/hellosprint-1.0-SNAPSHOT.jar
java -jar target/hellosprint-1.0-SNAPSHOT.jar --debug

# 测试
curl http://localhost:8080
```

### 3.2 Sprint Boot 官方库
