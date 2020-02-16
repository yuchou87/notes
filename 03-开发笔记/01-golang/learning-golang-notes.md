# Golang 学习笔记

## Part1 - 基础

### 1. Golang 入门

#### 1.1 main.go

```go
package main

import (
	"fmt"
)

func main() {
	fmt.Println("Hello World")
}

```

#### 1.2 运行

```shell
# 查看go语言版本
$ go version
go version go1.12.10 linux/amd64

# 启动Go module特性
$ GOMODULES11=ON
# 开启go mod包管理
$ go mod init
go: creating new go.mod: module github.com/yuchou87/learning-golang

# 运行main
$ go run main.go
Hello World
# 编译main
$ go build main.go
```

### 2. 基本数据类型

#### 2.1 数据类型

1. 基本类型，如 int 和 string 等
2. 集合类型，如 array 和 struct 等
3. 引用类型，如 pointer 和 slice 等
4. 接口类型，标准的接口类型

#### 2.2 Intergers

> 所有的数字类型，默认值为 0

```go
// 无符号uint8，可以存储 0-255
var my uint8
// 有符号int8，可以存储 -127 - 127
var myint int8

var myint uint16
var myint int16

var myint uint32
var myint int32

var myint uint64
var myint int64
```

```go
package main

import "fmt"

func main() {
	fmt.Println("Hello World")

	var myint int8
	for i := 0; i < 129; i++ {
		myint++
	}
	fmt.Println(myint)
}

```

#### 2.3 标准 int 类型

##### 2.3.1 类型转换

```go
var men uint8
men = 5

var women int16
women = 6

var people int

// 未转换类型，编译报错
people = men + women

// 类型转换
people = int(men) + int(women)
```

#### 2.4 浮点数字类型

```go
var f1 float32
var f2 float64

var maxFloat32 float32
maxFloat32 = 16777216

// 返回false
fmt.Println(maxFloat32 == maxFloat32 + 10)

// 16777216
fmt.Println(maxFloat32+10)
// 16777216
fmt.Println(maxFloat32+200000)
```

##### 2.4.1 float 和 int 互转

```go
// int转换float
var myint int
myfloat := float64(myint)

// float转换int
var myfloat2 float64
myint2 := int(myflat2)
```

#### 2.5 Bool 类型

> true 或 false

```go
var amazing bool
amaing = true

if amazing {
    subscribeToChannel()
}
```

> || 或 &&

```go
var isTrue bool = true
var isFalse bool = false

// AND操作
if isTrue && isFalse {
    fmt.Println("Both Conditions need to be True")
}

// OR操作
if isTrue || isFalse {
    fmt.Println("Only one condition needs to be True")
}
```

#### 2.6 String 类型

```go
var myName string
myName = "Elliot Forbes"
```

#### 2.7 Constant 类型

```go
const meaningOfLife = 42
```

### 3. 集合类型

#### 3.1 Arrays

```go
// 定义一个空的字符串array
var days []string

// 定义一个非空的字符串array
days := [...]string{"monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"}

fmt.Println(days[0])
fmt.Println(days[5])
```

#### 3.2 Slice

> 三个重要的概念：points、length 和 capacity

```go
days := [...]string{"monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"}

weekdays := days[0:5]
// This returns: [Monday Tuesday Wednesday Thursday Friday]
fmt.Println(weekdays)
```

#### 3.3 Maps

> 使用 hash 表

```go
youtubeSubscribers: = map[string]int{
    "TutorialEdge": 	2240,
    "MKBHD":			6580350,
    "Fun Fun Function":	171220,
}

// prints out 6580350
fmt.Println(youtubeSubscribers["MKBHD"])
```

#### 3.4 Structs

```go
// 定义person结构体
type Person struct {
    name 	string
    age 	int
}

// 声明一个 `Person` 类型
var myPerson Person

// 声明一个 `Person` 类型的elliot变量
elliot := Person{name: "Elliot", age: 24}

// 修改变量
elliot.age = 18
```

#### 3.5 Nested Structs（嵌套）

```go
package main

import "fmt"

func main() {
    type Person struct {
        name 	string
        age 	int
    }

    type Team struct {
        name 	string
        players [2]Person
    }

    // 声明空 `Team` 结构体
    var myTeam Team
    fmt.Println(myTeam)

    players := [...]Person{Person{name: "Forrest"}, Person{name: "Gordon"}}

    celtic := Team{name: "Celtic FC", players: players}
    fmt.Println(celtic)
}
```

### 4. 函数

> 1. 声明函数
> 2. return 多值

#### 4.1 函数声明

```go
func name(parameter-list) (result-list) {
    //
}
```

#### 4.2 简单示例

```go
package main

import (
    "fmt"
)

func myfunction(firstName string, lastName string) (string) {
    fullname := firstName + " " + lastName
    return fullname
}

func main() {
    fmt.Println("Hello World")

    fullName := myfunction("Elliot", "Forbes")
    fmt.Println(fullName)
}
```

#### 4.3 函数多值返回

```go
package main

import (
    "fmt"
)

func myfunction(firstName string, lastName string) (string, error) {
    return firstName + " " + lastName, nil
}

func main() {
  fmt.Println("Hello World")

  fullName, err := myfunction("Elliot", "Forbes")
  if err != nil {
    fmt.Println("Handle Error Case")
  }
  fmt.Println(fullName)
}
```

#### 4.4 匿名函数

> 同一般函数不同之处在于函数声明时缺少名称，但可以访问作用域内的任何变量

```go
package main

import (
	"fmt"
)

func addOne() func() int {
    var x int

    // 匿名函数返回int值
    return func() int {
        // 匿名函数访问父函数的x变量
        x++
        return x + 1
    }
}

func main() {
    myFunc := addOne()
    fmt.Println(myFunc())  	// 2
    fmt.Println(myFunc())	// 3
    fmt.Println(myFunc())	// 4
    fmt.Println(myFunc())	// 5
}
```

### 5. 方法

#### 5.1 简单示例

> 一般情况下，方法类型是复制一份数据做参数传递。指针类型，可以避免这种问题 `func (pointer *Pointer) myMethod()`

```go
package main

import (
	"fmt"
)

type Employee struct {
    Name string
}

func (e *Employee) UpdateName(newName string) {
    e.Name = newName
}

func (e *Employee) PrintName() {
    fmt.Println(e.Name)
}

func main() {
    var employee Employee
    employee.Name = "yuchou"
    employee.UpdateName("yc")
    employee.PrintName()
}
```

#### 5.2 函数和方法

> 函数需要携带 Guitarist 作为参数使用，然后是具体参考

```go
func UpdateGuitarist(guitarist *Guitarist, params ParamsStruct) {
    fmt.Println("This is a simple function")
}

// 函数调用
UpdateGuitarist(guitarist, params)
```

> 方法只需要具体参考，类似 python 的 self

```go
func (g *Guitarist) Update(params ParamsStruct) {
    fmt.Println("This is a simple function")
}

myGuitarist.Update(params)
```

### 6. 接口

#### 6.1 基本示例

> interface{} 通常允许将任何内容传递给函数或方法

```go
package main

import (
	"fmt"
)

func myFunc(a interface{}) {
    fmt.Println(a)
}

func main() {
    var my_age int
    my_age = 25

    myFunc(my_age)
}
```

#### 6.2 定义接口

> 定义一个接口，则必须要实现该 interface 类型中定义的所有功能和方法

```go
package main

import (
	"fmt"
)

type Guitarist interface {
    PlayGuitar()
}

type BaseGuitarist struct {
    Name string
}

type AcousticGuitarist struct {
    Name string
}

func (b BaseGuitarist) PlayGuitar() {
    fmt.Printf("%s plays the Bass Guitar\n", b.Name)
}

func (b AcousticGuitarist) PlayGuitar() {
    fmt.Printf("%s plays the Acoustic Guitar\n", b.Name)
}

func main() {
    var player BaseGuitarist
    player.Name = "Paul"
    player.PlayGuitar()

    var player2 AcousticGuitarist
    player2.Name = "Ringo"
    player2.PlayGuitar()

    var guitarists []Guitarist
    guitarists = append(guitarists, player)
    guitarists = append(guitarists, player2)


	for _, g := range guitarists {
		g.PlayGuitar()
	}
}
```

6.3 功能丰富的接口

>

```go
package main

import "fmt"

type Employee interface {
	Language() string
	Age() int
	Random() (string, error)
}

type Assistant struct {
	Name string
}

type Engineer struct {
	Name string
}

func (e Engineer) Language() string {
	return e.Name + " programs in Go"
}

func (e Engineer) Age() int {
	return 20
}

func (e Engineer) Random() (string, error) {
	return "ok", nil
}

func (a *Assistant) Language() string {
	return a.Name + " hi"
}

func (a *Assistant) Age() int {
	return 30
}

func (a *Assistant) Random() (string, error) {
	return "ok", nil
}

func main() {
	var staffs []Employee
	elliot := Engineer{Name: "Elliot"}

	yuchou := &Assistant{Name: "Yuchou"}

	staffs = append(staffs, elliot)
	staffs = append(staffs, yuchou)

	for _, p := range staffs {
		fmt.Println(p.Language())
	}
}
```

### 7.控制台输入读取

#### 7.1 全文读取

>

```go
package main

import (
	"bufio"
	"fmt"
	"os"
	"strings"
)

func main() {
	reader := bufio.NewReader(os.Stdin)
	fmt.Println("Simple Shell")
	fmt.Println("------------")

	for {
		fmt.Print("-> ")
		text, _ := reader.ReadString('\n')

		text = strings.Replace(text, "\n", "", -1)

		if strings.Compare("hi", text) == 0 {
			fmt.Println("hello, Yourself")
		}
	}
}
```

#### 7.2 单 UTF-8 编码字符处理

```go
package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	reader := bufio.NewReader(os.Stdin)
	char, _, err := reader.ReadRune()

	if err != nil {
		fmt.Println(err)
	}

	fmt.Println(err)

	switch char {
	case 'A':
		fmt.Println("A Key Pressed")
		break
	case 'a':
		fmt.Println("a Key Pressed")
		break
	}
}
```

#### 7.3 使用 Bufio 的 Scanner

```go
package main

import (
	"bufio"
	"fmt"
	"os"
)

func scanner() {
	scanner := bufio.NewScanner(os.Stdin)
	for scanner.Scan() {
		fmt.Println(scanner.Text())
	}
}

func main() {
	scanner()
}
```

### 8. 运行系统命令

#### 8.1 简单示例

```go
package main

import (
	"fmt"
	"os/exec"
	"runtime"
)

func execute() {
	out, err := exec.Command("ls").Output()

	if err != nil {
		fmt.Printf("%s", err)
	}

	fmt.Println("Command Successfully Executed")
	output := string(out[:])
	fmt.Println(output)

	out, err = exec.Command("pwd").Output()
	if err != nil {
		fmt.Printf("%s", err)
	}
	fmt.Println("Command Successfully Executed")
	output = string(out[:])
	fmt.Println(output)
}

func main() {
	if runtime.GOOS == "windows" {
		fmt.Println("Can't Execute this on a windows machine")
	} else {
		execute()
	}
}
```

#### 8.2 参数传递

> .Command() 是一个支持可变参数的函数

```go
package main

import (
	"fmt"
	"os/exec"
	"runtime"
)

func execute() {
	out, err := exec.Command("ls", "-ltr").Output()

	if err != nil {
		fmt.Printf("%s", err)
	}

	fmt.Println("Command Successfully Executed")
	output := string(out[:])
	fmt.Println(output)
}

func main() {
	if runtime.GOOS == "windows" {
		fmt.Println("Can't Execute this on a windows machine")
	} else {
		execute()
	}
}
```

### 9. 解析 JSON

#### 9.1 users.json

```json
{
  "users": [
    {
      "name": "Elliot",
      "type": "Reader",
      "age": 23,
      "social": {
        "facebook": "https://facebook.com",
        "twitter": "https://twitter.com"
      }
    },
    {
      "name": "Fraser",
      "type": "Author",
      "age": 17,
      "social": {
        "facebook": "https://facebook.com",
        "twitter": "https://twitter.com"
      }
    }
  ]
}
```

#### 9.2 简单示例

```go
package main

import (
	"encoding/json"
	"fmt"
	"io/ioutil"
	"os"
	"strconv"
)

// 定义Users结构体作为容器，保持users数组
type Users struct {
	Users []User `json:"users"`
}

// 定义User结构体作为容器，保存name、type、age和social links列表
type User struct {
	Name   string `json:"name"`
	Type   string `json:"type"`
	Age    int    `json:"age"`
	Social Social `json:"social"`
}

// 定义Social结构体作为容器，保存links列表
type Social struct {
	Facebook string `json:"facebook"`
	Twitter  string `json:"twitter"`
}

func main() {
	jsonFile, err := os.Open("users.json")

	if err != nil {
		fmt.Println(err)
	}

	fmt.Println("Successfully Opened users.json")
	defer jsonFile.Close()

	// 读取的jsonFile内容存储未byte array
	byteValue, _ := ioutil.ReadAll(jsonFile)

	// 初始化Users array
	var users Users

	// 解析jsonFile并保存到users
	json.Unmarshal(byteValue, &users)

	for i := 0; i < len(users.Users); i++ {
		fmt.Println("User Type: " + users.Users[i].Type)
		fmt.Println("User Age: " + strconv.Itoa(users.Users[i].Age))
		fmt.Println("User Name: " + users.Users[i].Name)
		fmt.Println("Facebook Url: " + users.Users[i].Social.Facebook)
	}
}
```

### 10. 解析 XML

#### 10.1 users.xml

```xml
<?xml version="1.0" encoding="UTF-8"?>
<users>
  <user type="admin">
    <name>Elliot</name>
    <social>
      <facebook>https://facebook.com</facebook>
      <twitter>https://twitter.com</twitter>
      <youtube>https://youtube.com</youtube>
    </social>
  </user>
  <user type="reader">
    <name>Fraser</name>
    <social>
      <facebook>https://facebook.com</facebook>
      <twitter>https://twitter.com</twitter>
      <youtube>https://youtube.com</youtube>
    </social>
  </user>
</users>
```

#### 10.2 简单示例

```go
package main

import (
	"encoding/xml"
	"fmt"
	"io/ioutil"
	"os"
)

// 定义Users结构体作为容器，保持users数组
type Users struct {
	XMLName xml.Name `xml:"users"`
	Users   []User   `xml:"user"`
}

// 定义User结构体作为容器，保存name、type、age和social links列表
type User struct {
	XMLName xml.Name `xml:"user"`
	Type    string   `xml:"type,attr"`
	Name    string   `xml:"name"`
	Social  Social   `xml:"social"`
}

// 定义Social结构体作为容器，保存links列表
type Social struct {
	XMLName  xml.Name `xml:"social"`
	Facebook string   `xml:"facebook"`
	Twitter  string   `xml:"twitter"`
	Youtube  string   `xml:"youtube"`
}

func main() {
	xmlFile, err := os.Open("users.xml")

	if err != nil {
		fmt.Println(err)
	}

	fmt.Println("Successfully Opened users.xml")
	defer xmlFile.Close()

	// 读取的xmlFile内容存储未byte array
	byteValue, _ := ioutil.ReadAll(xmlFile)

	// 初始化Users array
	var users Users

	// 解析xmlFile并保存到users
	xml.Unmarshal(byteValue, &users)

	for i := 0; i < len(users.Users); i++ {
		fmt.Println("User Type: " + users.Users[i].Type)
		fmt.Println("User Name: " + users.Users[i].Name)
		fmt.Println("Facebook Url: " + users.Users[i].Social.Facebook)
	}
}
```

### 11. init 函数

> 1. 可以用于变量初始化、数据库链接或服务注册等一次性的任务
> 2. 引入包时，使用\_操作，为了使用包的 init 函数，如数据库包

#### 11.1 初始化变量

```go
package main

import "fmt"

var name string

func init() {
	fmt.Println("This will get called on main initialization")
	name = "yuchou"
}

func main() {
	fmt.Println("My Wonderful Go Program")
	fmt.Printf("Name: %s\n", name)
}
```

#### 11.2 init 执行顺序

> 先执行 var 赋值，然后是 init 函数内的赋值操作

```go
package main

import "fmt"

var WhatIsThe = AnswerToLife()

func AnswerToLife() int {
	return 42
}

func init() {
	fmt.Println(WhatIsThe)
	WhatIsThe = 0
}

func main() {
	if WhatIsThe == 0 {
		fmt.Println("It's all a lie.")
	}
}
// 42
// It's all a lie.
```

#### 11.3 多个 init 函数的执行顺序

> init 顺序是从上到下执行

```go
package main

import "fmt"

var initCounter int

func init() {
	fmt.Println("Called First in Order of Declaration")
	initCounter++
}

func init() {
	fmt.Println("Called second in Order of Declaration")
	initCounter++
}

func main() {
	fmt.Println("Does nothing of any significance")
	fmt.Printf("Init Counter: %d\n", initCounter)
}
```

### 12. Sort 包

#### 12.1 使用 Sort 包

```go
package main

import (
	"fmt"
	"sort"
)

func main() {
	fmt.Println("Go Sorting Tutorial")

	myInts := []int{1, 3, 2, 6, 3, 4}
	fmt.Println(myInts)

	sort.Ints(myInts)
	fmt.Println(myInts)
}
// [1 3 2 6 3 4]
// [1 2 3 3 4 6]
```

#### 12.2 自定义 Sort 函数

> 自定义 Sort 函数需要实现 Len、Swap 和 Less 方法

```go
package main

import (
	"fmt"
	"sort"
)

type Programmer struct {
	Age int
}

type byAge []Programmer

// 返回项目数组的长度
func (p byAge) Len() int {
	return len(p)
}

// 交换两个元素在排序数组中的位置的函数
func (p byAge) Swap(i, j int) {
	p[i], p[j] = p[j], p[i]
}

// 据位置上的项目是否i小于位置上的项目返回值的函数j
func (p byAge) Less(i, j int) bool {
	return p[i].Age < p[j].Age
}

func main() {
	programmers := []Programmer{
		Programmer{Age: 30},
		Programmer{Age: 20},
		Programmer{Age: 50},
		Programmer{Age: 1000},
	}

	sort.Sort(byAge(programmers))

	fmt.Println(programmers)
}

// [{20} {30} {50} {1000}]
```

### 13. Tickers

> 1. Tickers，用于循环任务
> 2. Timers，用于一次性的任务

#### 13.1 简单示例

```go
package main

import (
	"fmt"
	"time"
)

func main() {
	fmt.Println("Go Tickers Tutorial")
	// 创建一个ticker，时间为一秒
	ticker := time.NewTicker(1 * time.Second)

	for _ = range ticker.C {
		fmt.Println("tock")
	}
}
```

#### 13.2 后台运行

```go
package main

import (
	"fmt"
	"time"
)

func backgroundTask() {
	// 创建一个ticker，时间为一秒
	ticker := time.NewTicker(1 * time.Second)

	for _ = range ticker.C {
		fmt.Println("tock")
	}
}

func main() {
	fmt.Println("Go Tickers Tutorial")

	go backgroundTask()

	fmt.Println("The rest of my application can continue")

    // 使用空的select{}无限保持主函数是运行状态
	select {}
}
```

### 14. Go Module

### 15. JSON 使用

#### 15.1 Marshal

##### 15.1 .1 简单示例(Marshal)

```go
package main

import (
	"encoding/json"
	"fmt"
)

type Book struct {
	Title  string `json:"title"`
	Author string `json:"author"`
}

func main() {
	book := Book{Title: "Learning Concurreny in Python", Author: "Elliot Forbes"}

	byteArray, err := json.Marshal(book)

	if err != nil {
		fmt.Println(err)
	}

	fmt.Println(string(byteArray))
}
```

##### 15.1.2 嵌套

```go
package main

import (
	"encoding/json"
	"fmt"
)

type Book struct {
	Title  string `json:"title"`
	Author Author `json:"author"`
}

type Author struct {
	Sales     int  `json:"book_sales"`
	Age       int  `json:"age"`
	Developer bool `json:"is_developer"`
}

func main() {
	author := Author{Sales: 3, Age: 25, Developer: true}
	book := Book{Title: "Learning Concurreny in Python", Author: author}

	byteArray, err := json.Marshal(book)

	if err != nil {
		fmt.Println(err)
	}

	fmt.Println(string(byteArray))
}
```

##### 15.1.3 缩进

```go
package main

import (
	"encoding/json"
	"fmt"
)

type Book struct {
	Title  string `json:"title"`
	Author Author `json:"author"`
}

type Author struct {
	Sales     int  `json:"book_sales"`
	Age       int  `json:"age"`
	Developer bool `json:"is_developer"`
}

func main() {
	author := Author{Sales: 3, Age: 25, Developer: true}
	book := Book{Title: "Learning Concurreny in Python", Author: author}

	byteArray, err := json.MarshalIndent(book, "", "  ")

	if err != nil {
		fmt.Println(err)
	}

	fmt.Println(string(byteArray))
}
```

#### 15.2 Unmarshal

##### 15.2.1 JSON(结构化数据)

```go
package main

import (
	"encoding/json"
	"fmt"
)

type SensorReading struct {
	Name     string `json:"name"`
	Capacity int    `json:"capacity"`
	Time     string `json:"time"`
}

func main() {
	jsonString := `{"name": "battery sensor", "capacity": 40, "time": "2019-01-21T19:07:28Z"}`

	var reading SensorReading
	err := json.Unmarshal([]byte(jsonString), &reading)
	if err != nil {
		fmt.Println(err)
	}

	fmt.Printf("%+v\n", reading)
}
```

##### 15.2.1 非结构化数据

> 使用 map[string]interface{}

```go
package main

import (
	"encoding/json"
	"fmt"
)

func main() {
	str := `{"name": "battery sensor", "capacity": 40, "time": "2019-01-21T19:07:28Z"}`

	var reading map[string]interface{}
	err := json.Unmarshal([]byte(str), &reading)

	if err != nil {
		fmt.Println(err)
	}
	fmt.Printf("%+v\n", reading)
}
```

## Part2 - 进阶

### 1. 使用 RESTful API 请求

```go
package main

import (
	"encoding/json"
	"fmt"
	"io/ioutil"
	"log"
	"net/http"
	"os"
)

type Response struct {
	Name    string    `json:"name"`
	Pokemon []Pokemon `json:"pokemon_entries"`
}

type Pokemon struct {
	EntryNo int            `json:"entry_number"`
	Species PokemonSpecies `json:"pokemon_species"`
}

type PokemonSpecies struct {
	Name string `json:"name"`
}

func main() {
	response, err := http.Get("http://pokeapi.co/api/v2/pokedex/kanto/")
	if err != nil {
		fmt.Print(err.Error())
		os.Exit(1)
	}

	responseData, err := ioutil.ReadAll(response.Body)
	if err != nil {
		log.Fatal(err)
	}

	var responseObject Response
	json.Unmarshal(responseData, &responseObject)

	fmt.Println(responseObject.Name)
	fmt.Println(len(responseObject.Pokemon))

	for i := 0; i < len(responseObject.Pokemon); i++ {
		fmt.Println(responseObject.Pokemon[i].Species.Name)
	}
}
```

### 2. 创建 RESTful API

#### 2.1 简单示例

```go
package main

import (
	"encoding/json"
	"fmt"
	"io/ioutil"
	"log"
	"net/http"

	"github.com/gorilla/mux"
)

type Article struct {
	Id      string `json:"id"`
	Title   string `json:"title"`
	Desc    string `json:"desc"`
	Content string `json:"content"`
}

var Articles []Article

func homePage(w http.ResponseWriter, r *http.Request) {
	fmt.Fprintf(w, "Welcome to the HomePage!")
	fmt.Println("Endpoint Hit: homepage")
}

func returnAllArticles(w http.ResponseWriter, r *http.Request) {
	fmt.Println("Endpoint Hit: returnAllArticles")
	json.NewEncoder(w).Encode(Articles)
}

func returnSingleArticle(w http.ResponseWriter, r *http.Request) {
	vars := mux.Vars(r)
	key := vars["id"]

	for _, article := range Articles {
		if article.Id == key {
			json.NewEncoder(w).Encode(article)
		}
	}
}

func createNewArticle(w http.ResponseWriter, r *http.Request) {
	// 1. 获取POST的body内容
	reqBody, _ := ioutil.ReadAll(r.Body)
	var article Article
	// 2. unmarshal到Article结构体
	json.Unmarshal(reqBody, &article)

	// 3. 添加到Articles Array
	Articles = append(Articles, article)
	json.NewEncoder(w).Encode(article)
}

func deleteArticle(w http.ResponseWriter, r *http.Request) {
	vars := mux.Vars(r)
	id := vars["id"]

	for index, article := range Articles {
		if article.Id == id {
			Articles = append(Articles[:index], Articles[index+1:]...)
		}
	}
}

func handleRequests() {
	r := mux.NewRouter().StrictSlash(true)
	r.HandleFunc("/", homePage)
	r.HandleFunc("/articles", returnAllArticles)
	r.HandleFunc("/article", createNewArticle).Methods("POST")
	r.HandleFunc("/article/{id}", deleteArticle).Methods("DELETE")
	r.HandleFunc("/article/{id}", returnSingleArticle)

	log.Fatal(http.ListenAndServe(":8000", r))
}

func main() {
	Articles = []Article{
		Article{Id: "1", Title: "Hello", Desc: "Article Description", Content: "Article Content"},
		Article{Id: "2", Title: "Hello 2", Desc: "Article Description", Content: "Article Content"},
	}

	handleRequests()
}
```

#### 2.2 运行

```go
$ Golang curl -XGET http://localhost:8000/
Welcome to the HomePage!%

$ curl -XGET http://localhost:8000/articles
[{"id":"1","title":"Hello","desc":"Article Description","content":"Article Content"},{"id":"2","title":"Hello 2","desc":"Article Description","content":"Article Content"}]

$ curl -XGET http://localhost:8000/article/1
{"id":"1","title":"Hello","desc":"Article Description","content":"Article Content"}

$ curl -XPOST http://localhost:8000/article -d '{"id":"3", "title": "test", "desc":"test Description","content":"test Content"}'
{"id":"3","title":"test","desc":"test Description","content":"test Content"}

$ curl -XGET http://localhost:8000/articles
[{"id":"1","title":"Hello","desc":"Article Description","content":"Article Content"},{"id":"2","title":"Hello 2","desc":"Article Description","content":"Article Content"},{"id":"3","title":"test","desc":"test Description","content":"test Content"}]

$ curl -XDELETE http://localhost:8000/article/3
$ curl -XGET http://localhost:8000/articles
[{"id":"1","title":"Hello","desc":"Article Description","content":"Article Content"},{"id":"2","title":"Hello 2","desc":"Article Description","content":"Article Content"}]
```

### 3. 创建一个网络工具

#### 3.1 简单示例

```go
package main

import (
	"fmt"
	"log"
	"net"
	"os"

	"github.com/urfave/cli"
)

func main() {
	app := cli.NewApp()
	app.Name = "Website Lookup CLI"
	app.Usage = "Let's you query IPs, CNAMEs, MX records and Name Servers!"

	myFlags := []cli.Flag{
		cli.StringFlag{
			Name:  "host",
			Value: "tutorialedge.net",
		},
	}

	app.Commands = []cli.Command{
		{
			Name:  "ns",
			Usage: "Looks Up the NameServers for a Particular Host",
			Flags: myFlags,
			Action: func(c *cli.Context) error {
				ns, err := net.LookupNS(c.String("url"))
				if err != nil {
					return err
				}

				for i := 0; i < len(ns); i++ {
					fmt.Println(ns[i].Host)
				}

				return nil
			},
		},
		{
			Name:  "ip",
			Usage: "Looks up the IP addresses for a particular host",
			Flags: myFlags,
			Action: func(c *cli.Context) error {
				ip, err := net.LookupIP(c.String("host"))
				if err != nil {
					fmt.Println(err)
				}

				for i := 0; i < len(ip); i++ {
					fmt.Println(ip[i])
				}

				return nil
			},
		},
		{
			Name:  "cname",
			Usage: "Looks up the CNAME for a particular host",
			Flags: myFlags,
			Action: func(c *cli.Context) error {
				cname, err := net.LookupCNAME(c.String("host"))
				if err != nil {
					fmt.Println(err)
				}

				fmt.Println(cname)
				return nil
			},
		},
		{
			Name:  "mx",
			Usage: "Looks up the MX records for a particular host",
			Flags: myFlags,
			Action: func(c *cli.Context) error {
				mx, err := net.LookupMX(c.String("host"))
				if err != nil {
					fmt.Println(err)
				}

				for i := 0; i < len(mx); i++ {
					fmt.Println(mx[i].Host, mx[i].Pref)
				}
				return nil
			},
		},
	}

	err := app.Run(os.Args)
	if err != nil {
		log.Fatal(err)
	}
}
```

#### 3.2 运行

```shell
$ ./main
NAME:
   Website Lookup CLI - Let's you query IPs, CNAMEs, MX records and Name Servers!

USAGE:
   main [global options] command [command options] [arguments...]

VERSION:
   0.0.0

COMMANDS:
   ns       Looks Up the NameServers for a Particular Host
   ip       Looks up the IP addresses for a particular host
   cname    Looks up the CNAME for a particular host
   mx       Looks up the MX records for a particular host
   help, h  Shows a list of commands or help for one command

GLOBAL OPTIONS:
   --help, -h     show help
   --version, -v  print the version

$ ./main ip --host www.baidu.com
14.215.177.39
14.215.177.38
```

### 4. 编写一个 Twitter Bot

```go
package main

import (
	"fmt"
	"log"
	"os"

	"github.com/dghubble/go-twitter/twitter"
	"github.com/dghubble/oauth1"
)

type Credentials struct {
	ConsumerKey       string
	ConsumerSecret    string
	AccessToken       string
	AccessTokenSecret string
}

func getClient(creds *Credentials) (*twitter.Client, error) {
	config := oauth1.NewConfig(creds.ConsumerKey, creds.ConsumerSecret)
	token := oauth1.NewToken(creds.AccessToken, creds.AccessTokenSecret)

	httpClient := config.Client(oauth1.NoContext, token)
	client := twitter.NewClient(httpClient)

	verifyParams := &twitter.AccountVerifyParams{
		SkipStatus:   twitter.Bool(true),
		IncludeEmail: twitter.Bool(true),
	}

	user, _, err := client.Accounts.VerifyCredentials(verifyParams)
	if err != nil {
		return nil, err
	}

	log.Printf("User's ACCOUNT:\n%+v\n", user)
	return client, nil
}

func main() {
	fmt.Println("Go-Twitter Bot v0.01")
	creds := Credentials{
		AccessToken:       os.Getenv("ACCESS_TOKEN"),
		AccessTokenSecret: os.Getenv("ACCESS_TOKEN_SECRET"),
		ConsumerKey:       os.Getenv("CONSUMER_KEY"),
		ConsumerSecret:    os.Getenv("CONSUMER_SECRET"),
	}

	fmt.Printf("%+v\n", creds)

	// 1. 创建client连接
	client, err := getClient(&creds)
	if err != nil {
		log.Println("Error getting Twitter Client")
		log.Println(err)
	}

	fmt.Printf("%+v\n", client)

	// 2. 发送twitter
	tweet, resp, err := client.Statuses.Update("A Test Tweet from a new Bot I'm building!", nil)
	if err != nil {
		log.Println(err)
	}

	log.Printf("%+v\n", resp)
	log.Printf("%+v\n", tweet)

	// 3. 搜索twitter
	search, resp, err := client.Search.Tweets(&twitter.SearchTweetParams{
		Query: "Golang",
	})
	if err != nil {
		log.Print(err)
	}

	log.Printf("%+v\n", resp)
	log.Printf("%+v\n", search)
}
```

### 5. ORM 教程

#### 5.1 简单示例

```go
package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"

	"github.com/gorilla/mux"
	"github.com/jinzhu/gorm"
	_ "github.com/jinzhu/gorm/dialects/sqlite"
)

type User struct {
	gorm.Model
	Name  string
	Email string
}

func initialMigration() {
	db, err := gorm.Open("sqlite3", "test.db")
	if err != nil {
		fmt.Println(err.Error())
		panic("failed to connect database")
	}
	defer db.Close()

	db.AutoMigrate(&User{})
}

func allUsers(w http.ResponseWriter, r *http.Request) {
	fmt.Fprintf(w, "All Users Endpoint Hit")

	db, err := gorm.Open("sqlite3", "test.db")
	if err != nil {
		panic("failed to connect database")
	}
	defer db.Close()

	var users []User
	db.Find(&users)
	fmt.Println("{}", users)

	json.NewEncoder(w).Encode(users)
}

func newUser(w http.ResponseWriter, r *http.Request) {
	fmt.Fprintf(w, "New User Endpoint Hit")

	db, err := gorm.Open("sqlite3", "test.db")
	if err != nil {
		panic("failed to connect database")
	}
	defer db.Close()

	vars := mux.Vars(r)
	name := vars["name"]
	email := vars["email"]

	db.Create(&User{Name: name, Email: email})
	fmt.Fprintf(w, "New User Successfully Created")
}

func deleteUser(w http.ResponseWriter, r *http.Request) {
	fmt.Fprintf(w, "Delete User Endpoint Hit")

	db, err := gorm.Open("sqlite3", "test.db")
	if err != nil {
		panic("failed to connect database")
	}
	defer db.Close()

	vars := mux.Vars(r)
	name := vars["name"]

	var user User
	db.Where("name = ?", name).Find(&user)
	db.Delete(&user)

	fmt.Fprintf(w, "Successfully Deleted User")
}

func updateUser(w http.ResponseWriter, r *http.Request) {
	fmt.Fprintf(w, "Update User Endpoint Hit")

	db, err := gorm.Open("sqlite3", "test.db")
	if err != nil {
		panic("failed to connect database")
	}
	defer db.Close()

	vars := mux.Vars(r)
	name := vars["name"]
	email := vars["email"]

	var user User
	db.Where("name = ?", name).Find(&user)

	user.Email = email

	db.Save(&user)
	fmt.Fprintf(w, "Successfully Updated User")
}

func handleRqeusts() {
	r := mux.NewRouter().StrictSlash(true)
	r.HandleFunc("/users", allUsers).Methods("GET")
	r.HandleFunc("/user/{name}", deleteUser).Methods("DELETE")
	r.HandleFunc("/user/{name}/{email}", updateUser).Methods("PUT")
	r.HandleFunc("/user/{name}/{email}", newUser).Methods("POST")

	log.Fatal(http.ListenAndServe(":8080", r))
}

func main() {
	fmt.Println("Go ORM Tutorial")

	initialMigration()

	handleRqeusts()
}
```

#### 5.2 运行

```go
$ curl -XGET http://localhost:8080/users
All Users Endpoint Hit[{"ID":1,"CreatedAt":"2019-10-02T10:11:22.412262062+08:00","UpdatedAt":"2019-10-02T10:11:22.412262062+08:00","DeletedAt":null,"Name":"test","Email":"test@example.com"}]
$ curl -XPOST http://localhost:8080/user/test/test@example.com
New User Endpoint HitNew User Successfully Created%
```

### 6. MYSQL 教程

```go
package main

import (
	"database/sql"
	"fmt"
	"log"

	_ "github.com/go-sql-driver/mysql"
)

type Tag struct {
	ID   int    `json:"id"`
	Name string `json:"name"`
}

func main() {
	fmt.Println("Go MySQL Tutorial")

	db, err := sql.Open("mysql", "username:password@tcp(127.0.0.1:3306)/test")
	if err != nil {
		panic(err.Error())
	}
	defer db.Close()

	// 1. 查询所有记录
	results, err := db.Query("SELECT id, name FROM tags")
	if err != nil {
		panic(err.Error())
	}

	for results.Next() {
		var tag Tag
		err = results.Scan(&tag.ID, &tag.Name)
		if err != nil {
			panic(err.Error())
		}
		log.Printf(tag.Name)
	}

	// 2. 查询单条记录
	var tag Tag
	err = db.QueryRow("SELECT id, name FROM tags where id = ?", 2).Scan(&tag.ID, &tag.Name)
	if err != nil {
		panic(err.Error())
	}

	log.Println(tag.ID)
	log.Println(tag.Name)

	// 3. 插入记录
	insert, err := db.Query("INSERT INTO test VALUES (2, 'TEST')")
	if err != nil {
		panic(err.Error())
	}
	defer insert.Close()
}
```

### 7. 闭包

> 闭包是可以访问其之外的一个函数值

```go
package main

import "fmt"

func getLimit() func() int {
	limit := 10
	return func() int {
		limit--
		return limit
	}
}

func main() {
	limit := getLimit()
	fmt.Println(limit()) // 9
	fmt.Println(limit()) // 8

	limit2 := getLimit()
	fmt.Println(limit2()) // 9
	fmt.Println(limit2()) // 8

	fmt.Println(limit()) // 7

}
```

### 8. 可变函数

```go
package main

import "fmt"

func myVariadicFunction(args ...string) {
	fmt.Println(args)
}

func main() {
	myVariadicFunction("hello", "world")
}
```

### 9. 环境变量使用

```go
package main

import (
	"fmt"
	"os"
)

func main() {
	fmt.Println("Reading Environment Variable")

	var databasePass string
	databasePass = os.Getenv("DATABASE_PASS")
	fmt.Printf("Database Password: %s\n", databasePass)

	fmt.Println("Setting Environment Variable")

	err := os.Setenv("DATABASE_PASS", "newunicorns")
	if err != nil {
		fmt.Println(err)
	}

	databasePass = os.Getenv("DATABASE_PASS")
	fmt.Printf("Database Password: %s\n", databasePass)
}
```

### 10. 装饰器模式

> 装饰器允许包装已有的函数，如添加或自定义功能或函数

```go
package main

import (
	"fmt"
	"time"
)

func myFunc() {
	fmt.Println("Hello World")
	time.Sleep(1 * time.Second)
}

func main() {
	fmt.Printf("Type: %T\n", myFunc)
}

// Type: func()
```

#### 10.1 函数作为参数

```go
package main

import (
	"fmt"
	"time"
)

func myFunc() {
	fmt.Println("Hello World")
	time.Sleep(1 * time.Second)
}

// 接收函数作为参数
func coolFunc(a func()) {
	fmt.Println("enter func")
	a()
	fmt.Println("leave func")
}

func main() {
	fmt.Printf("Type: %T\n", myFunc)

	// 传递myFunc函数
	coolFunc(myFunc)
}
```

#### 10.2 简单装饰器

```go
package main

import (
	"fmt"
	"time"
)

func myFunc() {
	fmt.Println("Hello World")
	time.Sleep(1 * time.Second)
}

// 接收函数作为参数
func coolFunc(a func()) {
	fmt.Printf("Starting function execution: %s\n", time.Now())
	a()
	fmt.Printf("End of function execution: %s\n", time.Now())
}

func main() {
	fmt.Printf("Type: %T\n", myFunc)

	// 传递myFunc函数
	coolFunc(myFunc)
}

```

#### 10.3 真实例子

```go
package main

import (
	"fmt"
	"log"
	"net/http"
)

func isAuthorized(endpoint func(w http.ResponseWriter, r *http.Request)) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		fmt.Println("Checking to see if Authorized header set...")

		if val, ok := r.Header["Authorized"]; ok {
			fmt.Println(val)
			if val[0] == "true" {
				fmt.Println("Header is set! We can serve content!")
				endpoint(w, r)
			}
		} else {
			fmt.Println("Not Authorized!!")
			fmt.Fprintf(w, "Not Authorized!!")
		}
	})
}

func homePage(w http.ResponseWriter, r *http.Request) {
	fmt.Println("Endpoint Hit: homePage")
	fmt.Fprintf(w, "Welcome to the HomePage!")
}

func handleRequests() {
	http.Handle("/", isAuthorized(homePage))
	log.Fatal(http.ListenAndServe(":8081", nil))
}

func main() {
	handleRequests()
}

```

## Part3 - 高级篇

### 1. Websockets 使用

> 长连接，可以减少网络流量及并发

#### 1.1 Go 服务代码

```go
package main

import (
	"fmt"
	"log"
	"net/http"

	socketio "github.com/googollee/go-socket.io"
)

func main() {

	server, err := socketio.NewServer(nil)
	if err != nil {
		log.Fatal(err)
	}

	server.OnConnect("/", func(s socketio.Conn) error {
		s.SetContext("")
		fmt.Println("connected:", s.ID())
		return nil
	})
	server.OnEvent("/", "notice", func(s socketio.Conn, msg string) {
		fmt.Println("notice:", msg)
		s.Emit("reply", "have "+msg)
	})
	server.OnEvent("/chat", "msg", func(s socketio.Conn, msg string) string {
		s.SetContext(msg)
		return "recv " + msg
	})
	server.OnEvent("/", "bye", func(s socketio.Conn) string {
		last := s.Context().(string)
		s.Emit("bye", last)
		s.Close()
		return last
	})
	server.OnError("/", func(e error) {
		fmt.Println("meet error:", e)
	})
	server.OnDisconnect("/", func(s socketio.Conn, msg string) {
		fmt.Println("closed", msg)
	})

	go server.Serve()
	defer server.Close()

	http.Handle("/socket.io/", server)
	http.Handle("/", http.FileServer(http.Dir("./static")))
	log.Println("Serving at localhost:8000...")
	log.Fatal(http.ListenAndServe(":8000", nil))
}
```

#### 1.2 前端代码(待补充)

### 2. Protocol Buffer 使用

#### 2.1 简单示例

##### 2.1.1 person.proto

```protobuf
syntax="proto3";

package main;

message Person {
    string name = 1;
    int32 age = 2;
}
```

##### 2.1.2 main.go

```go
package main

import (
	fmt "fmt"
	"log"

	proto "github.com/golang/protobuf/proto"
)

func main() {
	elliot := &Person{
		Name: "Elliot",
		Age:  24,
	}

	data, err := proto.Marshal(elliot)
	if err != nil {
		log.Fatal("marshaling error: ", err)
	}

    // 输出原始的protobuf对象
	fmt.Println(data)

    // 解析protobuf对象
	newElliot := &Person{}
	err = proto.Unmarshal(data, newElliot)
	if err != nil {
		log.Fatal("unmarshaling error: ", err)
	}

	fmt.Println(newElliot.GetAge())
	fmt.Println(newElliot.GetName())
}
```

##### 2.1.3 运行

```shell
$ protoc --go_out=. *.proto
$ go run .
[10 6 69 108 108 105 111 116 16 24]
24
Elliot
```

#### 2.2 嵌套使用

##### 2.2.1 person.proto

```protobuf
syntax="proto3";

package main;

message SocialFollowers {
    int32 youtube = 1;
    int32 twitter = 2;
}

message Person {
    string name = 1;
    int32 age = 2;
    SocialFollowers socialFollowers = 3;
}
```

##### 2.2.2 main.go

```django
package main

import (
	fmt "fmt"
	"log"

	proto "github.com/golang/protobuf/proto"
)

func main() {
	elliot := &Person{
		Name: "Elliot",
		Age:  24,
		SocialFollowers: &SocialFollowers{
			Youtube: 2500,
			Twitter: 1400,
		},
	}

	data, err := proto.Marshal(elliot)
	if err != nil {
		log.Fatal("marshaling error: ", err)
	}

	fmt.Println(data)

	newElliot := &Person{}
	err = proto.Unmarshal(data, newElliot)
	if err != nil {
		log.Fatal("unmarshaling error: ", err)
	}

	fmt.Println(newElliot.GetAge())
	fmt.Println(newElliot.GetName())
	fmt.Println(newElliot.SocialFollowers.GetTwitter())
	fmt.Println(newElliot.SocialFollowers.GetYoutube())
}
```

##### 2.2.3 运行

```go
$ protoc --go_out=. *.proto
$ go run .
[10 6 69 108 108 105 111 116 16 24 26 6 8 196 19 16 248 10]
24
Elliot
1400
2500
```

### 3. Oauth2 教程

> 1. 客户端先向服务器发起资源访问授权请求，资源属主授权或拒绝该请求
> 2. 通过授权后，服务器会返回客户端一个 access token，然后客户端使用该 token 请求相关资源

#### 3.1 server.go

```go
package server

import (
	"log"
	"net/http"
	"net/url"
	"os"

	"github.com/go-session/session"
	"gopkg.in/oauth2.v3/errors"
	"gopkg.in/oauth2.v3/manage"
	"gopkg.in/oauth2.v3/models"
	"gopkg.in/oauth2.v3/server"
	"gopkg.in/oauth2.v3/store"
)

func main() {
	manager := manage.NewDefaultManager()
	// token store
	manager.MustTokenStorage(store.NewMemoryTokenStore())

	clientStore := store.NewClientStore()
	clientStore.Set("222222", &models.Client{
		ID:     "222222",
		Secret: "22222222",
		Domain: "http://localhost:9094",
	})
	manager.MapClientStorage(clientStore)

	srv := server.NewServer(server.NewConfig(), manager)
	srv.SetUserAuthorizationHandler(userAuthorizeHandler)

	srv.SetInternalErrorHandler(func(err error) (re *errors.Response) {
		log.Println("Internal Error:", err.Error())
		return
	})

	srv.SetResponseErrorHandler(func(re *errors.Response) {
		log.Println("Response Error:", re.Error.Error())
	})

	http.HandleFunc("/login", loginHandler)
	http.HandleFunc("/auth", authHandler)

	http.HandleFunc("/authorize", func(w http.ResponseWriter, r *http.Request) {
		err := srv.HandleAuthorizeRequest(w, r)
		if err != nil {
			http.Error(w, err.Error(), http.StatusBadRequest)
		}
	})

	http.HandleFunc("/token", func(w http.ResponseWriter, r *http.Request) {
		err := srv.HandleTokenRequest(w, r)
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
		}
	})

	log.Println("Server is running at 9096 port.")
	log.Fatal(http.ListenAndServe(":9096", nil))
}

func userAuthorizeHandler(w http.ResponseWriter, r *http.Request) (userID string, err error) {
	store, err := session.Start(nil, w, r)
	if err != nil {
		return
	}

	uid, ok := store.Get("UserID")
	if !ok {
		if r.Form == nil {
			r.ParseForm()
		}
		store.Set("ReturnUri", r.Form)
		store.Save()

		w.Header().Set("Location", "/login")
		w.WriteHeader(http.StatusFound)
		return
	}
	userID = uid.(string)
	store.Delete("UserID")
	store.Save()
	return
}

func loginHandler(w http.ResponseWriter, r *http.Request) {
	store, err := session.Start(nil, w, r)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	if r.Method == "POST" {
		store.Set("LoggedInUserID", "000000")
		store.Save()

		w.Header().Set("Location", "/auth")
		w.WriteHeader(http.StatusFound)
		return
	}
	outputHTML(w, r, "static/login.html")
}

func authHandler(w http.ResponseWriter, r *http.Request) {
	store, err := session.Start(nil, w, r)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	if _, ok := store.Get("LoggedInUserID"); !ok {
		w.Header().Set("Location", "/login")
		w.WriteHeader(http.StatusFound)
		return
	}

	if r.Method == "POST" {
		var form url.Values
		if v, ok := store.Get("ReturnUri"); ok {
			form = v.(url.Values)
		}
		u := new(url.URL)
		u.Path = "/authorize"
		u.RawQuery = form.Encode()
		w.Header().Set("Location", u.String())
		w.WriteHeader(http.StatusFound)
		store.Delete("Form")

		if v, ok := store.Get("LoggedInUserID"); ok {
			store.Set("UserID", v)
		}
		store.Save()

		return
	}
	outputHTML(w, r, "static/auth.html")
}

func outputHTML(w http.ResponseWriter, req *http.Request, filename string) {
	file, err := os.Open(filename)
	if err != nil {
		http.Error(w, err.Error(), 500)
		return
	}
	defer file.Close()
	fi, _ := file.Stat()
	http.ServeContent(w, req, file.Name(), fi.ModTime(), file)
}
```

#### 3.2 main.go

```go
package client

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"net/http"

	"golang.org/x/oauth2"
)

var (
	config = oauth2.Config{
		ClientID:     "222222",
		ClientSecret: "22222222",
		Scopes:       []string{"all"},
		RedirectURL:  "http://localhost:9094/oauth2",
		// This points to our Authorization Server
		// if our Client ID and Client Secret are valid
		// it will attempt to authorize our user
		Endpoint: oauth2.Endpoint{
			AuthURL:  "http://localhost:9096/authorize",
			TokenURL: "http://localhost:9096/token",
		},
	}
)

// Homepage
func HomePage(w http.ResponseWriter, r *http.Request) {
	fmt.Println("Homepage Hit!")
	u := config.AuthCodeURL("xyz")
	http.Redirect(w, r, u, http.StatusFound)
}

// Authorize
func Authorize(w http.ResponseWriter, r *http.Request) {
	r.ParseForm()
	state := r.Form.Get("state")
	if state != "xyz" {
		http.Error(w, "State invalid", http.StatusBadRequest)
		return
	}

	code := r.Form.Get("code")
	if code == "" {
		http.Error(w, "Code not found", http.StatusBadRequest)
		return
	}

	token, err := config.Exchange(context.Background(), code)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	e := json.NewEncoder(w)
	e.SetIndent("", "  ")
	e.Encode(*token)
}

func main() {

	// 1 - We attempt to hit our Homepage route
	// if we attempt to hit this unauthenticated, it
	// will automatically redirect to our Auth
	// server and prompt for login credentials
	http.HandleFunc("/", HomePage)

	// 2 - This displays our state, code and
	// token and expiry time that we get back
	// from our Authorization server
	http.HandleFunc("/oauth2", Authorize)

	// 3 - We start up our Client on port 9094
	log.Println("Client is running at 9094 port.")
	log.Fatal(http.ListenAndServe(":9094", nil))
}
```

### 4. AES 对称加密

#### 4.1 encrypt.go

```go
package main

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/rand"
	fmt "fmt"
	"io"
	"io/ioutil"
)

func main() {
	fmt.Println("Encryption Program v0.01")

	text := []byte("My Super Secret Code Stuff")
	key := []byte("passphrasewhichneedstobe32bytes!")

	// 1. 使用key生成32位的密钥
	c, err := aes.NewCipher(key)
	if err != nil {
		fmt.Println(err)
	}

	// 2. 使用GCM加密算法
	gcm, err := cipher.NewGCM(c)
	if err != nil {
		fmt.Println(err)
	}

	// 3. 创建一个随机数数组
	nonce := make([]byte, gcm.NonceSize())
	// 4. 填充随机数
	if _, err = io.ReadFull(rand.Reader, nonce); err != nil {
		fmt.Println(err)
	}

	// 5. 加密
	err = ioutil.WriteFile("myfile.data", gcm.Seal(nonce, nonce, text, nil), 0777)
	if err != nil {
		fmt.Println(err)
	}
}

```

#### 4.2 decrypt.go

```go
package main

import (
	"crypto/aes"
	"crypto/cipher"
	fmt "fmt"
	"io/ioutil"
)

func main() {
	fmt.Println("Decryption Program v0.01")

	key := []byte("passphrasewhichneedstobe32bytes!")
	ciphertext, err := ioutil.ReadFile("myfile.data")

	if err != nil {
		fmt.Println(err)
	}

	c, err := aes.NewCipher(key)
	if err != nil {
		fmt.Println(err)
	}

	gcm, err := cipher.NewGCM(c)
	if err != nil {
		fmt.Println(err)
	}

	nonceSize := gcm.NonceSize()
	if len(ciphertext) < nonceSize {
		fmt.Println(err)
	}

	nonce, ciphertext := ciphertext[:nonceSize], ciphertext[nonceSize:]
	plaintext, err := gcm.Open(nil, nonce, ciphertext, nil)
	if err != nil {
		fmt.Println(err)
	}

	fmt.Println(string(plaintext))
}

```

### 5. JWT 教程

> 1. 身份验证，最常用的做法
> 2. 信息交换，安全传输信息

#### 5.1 service.go

```go
package main

import (
	"fmt"
	"log"
	"net/http"

	"github.com/dgrijalva/jwt-go"
)

var mySigningKey = []byte("captainjacksparrowsayshi")

func isAuthorized(endpoint func(w http.ResponseWriter, r *http.Request)) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Header["Token"] != nil {
			token, err := jwt.Parse(r.Header["Token"][0], func(token *jwt.Token) (interface{}, error) {
				if _, ok := token.Method.(*jwt.SigningMethodHMAC); !ok {
					return nil, fmt.Errorf("There was an error")
				}
				return mySigningKey, nil
			})
			if err != nil {
				fmt.Fprintf(w, err.Error())
			}

			if token.Valid {
				endpoint(w, r)
			}
		} else {
			fmt.Fprintf(w, "Not Authorized")
		}
	})
}

func homePage(w http.ResponseWriter, r *http.Request) {
	fmt.Fprintf(w, "Hello World")
	fmt.Println("Endpoint Hit: homePage")
}

func handleRequests() {
	http.Handle("/", isAuthorized(homePage))
	log.Fatal(http.ListenAndServe(":9000", nil))
}

func main() {
	handleRequests()
}

```

#### 5.2 client.go

```django
package main

import (
	fmt "fmt"
	"io/ioutil"
	"log"
	"net/http"
	"time"

	"github.com/dgrijalva/jwt-go"
)

var mySigningKey = []byte("captainjacksparrowsayshi")

func homePage(w http.ResponseWriter, r *http.Request) {
	validToken, err := GenerateJWT()
	if err != nil {
		fmt.Println("Failed to generate token")
	}

	client := &http.Client{}
	req, _ := http.NewRequest("GET", "http://localhost:9000", nil)
	req.Header.Set("Token", validToken)
	res, err := client.Do(req)
	if err != nil {
		fmt.Fprintf(w, "Error: %s", err.Error())
	}

	body, err := ioutil.ReadAll(res.Body)
	if err != nil {
		fmt.Println(err)
	}
	fmt.Fprintf(w, string(body))
}

func GenerateJWT() (string, error) {
	token := jwt.New(jwt.SigningMethodHS256)

	claims := token.Claims.(jwt.MapClaims)
	claims["authorized"] = true
	claims["client"] = "Elliot Forbes"
	claims["exp"] = time.Now().Add(time.Minute * 30).Unix()

	tokenString, err := token.SignedString(mySigningKey)
	if err != nil {
		fmt.Errorf("Something Went Wrong: %s", err.Error())
		return "", err
	}

	return tokenString, nil
}

func handleRequests() {
	http.HandleFunc("/", homePage)

	log.Fatal(http.ListenAndServe(":9001", nil))
}

func main() {
	handleRequests()
}

```

### 6. GraphQL 入门教程

> 通过定义查询结构，可以减少非必要的数据

#### 简单示例 1

```go
package main

import (
	"encoding/json"
	"fmt"
	"log"

	"github.com/graphql-go/graphql"
)

func main() {
	// 1. 先创建Schema
	fields := graphql.Fields{
		"hello": &graphql.Field{
			Type: graphql.String,
			Resolve: func(p graphql.ResolveParams) (interface{}, error) {
				return "world", nil
			},
		},
	}

	rootQuery := graphql.ObjectConfig{Name: "RootQuery", Fields: fields}
	schemaConfig := graphql.SchemaConfig{Query: graphql.NewObject(rootQuery)}
	schema, err := graphql.NewSchema(schemaConfig)
	if err != nil {
		log.Fatalf("failed to create new schema, error: %v", err)
	}

	// 2. 创建Query
	query := `
        {
            hello
        }
	`
	params := graphql.Params{Schema: schema, RequestString: query}
	r := graphql.Do(params)
	if len(r.Errors) > 0 {
		log.Fatalf("failed to execute graphql operation, errors: %+v", r.Errors)
	}

	rJSON, _ := json.Marshal(r)
	fmt.Printf("%s \n", rJSON)
}
// {"data":{"hello":"world"}}
```

#### 简单示例 2

```go
package main

import (
	"encoding/json"
	"fmt"
	"log"

	"github.com/graphql-go/graphql"
)

type Tutorial struct {
	ID       int
	Title    string
	Author   Author
	Comments []Comment
}

type Author struct {
	Name      string
	Tutorials []int
}

type Comment struct {
	Body string
}

func populate() []Tutorial {
	author := &Author{Name: "Elliot Forbes", Tutorials: []int{1, 2}}
	tutorial := Tutorial{
		ID:     1,
		Title:  "Go GraphQL Tutorial",
		Author: *author,
		Comments: []Comment{
			Comment{Body: "First Comment"},
		},
	}
	tutorial2 := Tutorial{
		ID:     2,
		Title:  "Go GraphQL Tutorial - Part 2",
		Author: *author,
		Comments: []Comment{
			Comment{Body: "Second Comment"},
		},
	}

	var tutorials []Tutorial
	tutorials = append(tutorials, tutorial)
	tutorials = append(tutorials, tutorial2)

	return tutorials
}

var authorType = graphql.NewObject(
	graphql.ObjectConfig{
		Name: "Author",
		Fields: graphql.Fields{
			"Name": &graphql.Field{
				Type: graphql.String,
			},
			"Tutorials": &graphql.Field{
				Type: graphql.NewList(graphql.Int),
			},
		},
	},
)

var commentType = graphql.NewObject(
	graphql.ObjectConfig{
		Name: "Comment",
		Fields: graphql.Fields{
			"body": &graphql.Field{
				Type: graphql.String,
			},
		},
	},
)

var tutorialType = graphql.NewObject(
	graphql.ObjectConfig{
		Name: "Tutorial",
		Fields: graphql.Fields{
			"id": &graphql.Field{
				Type: graphql.Int,
			},
			"title": &graphql.Field{
				Type: graphql.String,
			},
			"author": &graphql.Field{
				Type: authorType,
			},
			"comments": &graphql.Field{
				Type: graphql.NewList(commentType),
			},
		},
	},
)

func main() {

	tutorials := populate()

	// Schema
	fields := graphql.Fields{
		"tutorial": &graphql.Field{
			Type:        tutorialType,
			Description: "Get Tutorial By ID",
			Args: graphql.FieldConfigArgument{
				"id": &graphql.ArgumentConfig{
					Type: graphql.Int,
				},
			},
			Resolve: func(p graphql.ResolveParams) (interface{}, error) {
				id, ok := p.Args["id"].(int)
				if ok {
					// Find tutorial
					for _, tutorial := range tutorials {
						if int(tutorial.ID) == id {
							return tutorial, nil
						}
					}
				}
				return nil, nil
			},
		},
		"list": &graphql.Field{
			Type:        graphql.NewList(tutorialType),
			Description: "Get Tutorial List",
			Resolve: func(params graphql.ResolveParams) (interface{}, error) {
				return tutorials, nil
			},
		},
	}
	rootQuery := graphql.ObjectConfig{Name: "RootQuery", Fields: fields}
	schemaConfig := graphql.SchemaConfig{Query: graphql.NewObject(rootQuery)}
	schema, err := graphql.NewSchema(schemaConfig)
	if err != nil {
		log.Fatalf("failed to create new schema, error: %v", err)
	}

	// Query
	query := `
		{
			list {
				title
				author {
					Name
					Tutorials
				}
			}
		}
	`
	params := graphql.Params{Schema: schema, RequestString: query}
	r := graphql.Do(params)
	if len(r.Errors) > 0 {
		log.Fatalf("failed to execute graphql operation, errors: %+v", r.Errors)
	}
	rJSON, _ := json.Marshal(r)
	fmt.Printf("%s \n", rJSON)
}
//{"data":{"list":[{"author":{"Name":"Elliot Forbes","Tutorials":[1,2]},"title":"Go GraphQL Tutorial"},{"author":{"Name":"Elliot Forbes","Tutorials":[1,2]},"title":"Go GraphQL Tutorial - Part 2"}]}}
```

#### 简单示例 3(db)

```go
package main

import (
	"encoding/json"
	"fmt"
	"log"

	"github.com/graphql-go/graphql"
)

var tutorials []Tutorial

type Tutorial struct {
	ID       int
	Title    string
	Author   Author
	Comments []Comment
}

type Author struct {
	Name      string
	Tutorials []int
}

type Comment struct {
	Body string
}

func populate() []Tutorial {
	author := &Author{Name: "Elliot Forbes", Tutorials: []int{1, 2}}
	tutorial := Tutorial{
		ID:     1,
		Title:  "Go GraphQL Tutorial",
		Author: *author,
		Comments: []Comment{
			Comment{Body: "First Comment"},
		},
	}
	tutorial2 := Tutorial{
		ID:     2,
		Title:  "Go GraphQL Tutorial - Part 2",
		Author: *author,
		Comments: []Comment{
			Comment{Body: "Second Comment"},
		},
	}

	var tutorials []Tutorial
	tutorials = append(tutorials, tutorial)
	tutorials = append(tutorials, tutorial2)

	return tutorials
}

var authorType = graphql.NewObject(
	graphql.ObjectConfig{
		Name: "Author",
		Fields: graphql.Fields{
			"Name": &graphql.Field{
				Type: graphql.String,
			},
			"Tutorials": &graphql.Field{
				Type: graphql.NewList(graphql.Int),
			},
		},
	},
)

var commentType = graphql.NewObject(
	graphql.ObjectConfig{
		Name: "Comment",
		Fields: graphql.Fields{
			"body": &graphql.Field{
				Type: graphql.String,
			},
		},
	},
)

var tutorialType = graphql.NewObject(
	graphql.ObjectConfig{
		Name: "Tutorial",
		Fields: graphql.Fields{
			"id": &graphql.Field{
				Type: graphql.Int,
			},
			"title": &graphql.Field{
				Type: graphql.String,
			},
			"author": &graphql.Field{
				Type: authorType,
			},
			"comments": &graphql.Field{
				Type: graphql.NewList(commentType),
			},
		},
	},
)

var mutationType = graphql.NewObject(graphql.ObjectConfig{
	Name: "Mutation",
	Fields: graphql.Fields{
		"create": &graphql.Field{
			Type:        tutorialType,
			Description: "Create a new Tutorial",
			Args: graphql.FieldConfigArgument{
				"title": &graphql.ArgumentConfig{
					Type: graphql.NewNonNull(graphql.String),
				},
			},
			Resolve: func(params graphql.ResolveParams) (interface{}, error) {
				tutorial := Tutorial{
					Title: params.Args["title"].(string),
				}
				tutorials = append(tutorials, tutorial)
				return tutorial, nil
			},
		},
	},
})

func main() {
	tutorials = populate()

	// Schema
	fields := graphql.Fields{
		"tutorial": &graphql.Field{
			Type:        tutorialType,
			Description: "Get Tutorial By ID",
			Args: graphql.FieldConfigArgument{
				"id": &graphql.ArgumentConfig{
					Type: graphql.Int,
				},
			},
			Resolve: func(p graphql.ResolveParams) (interface{}, error) {
				id, ok := p.Args["id"].(int)
				if ok {
					// Find tutorial
					for _, tutorial := range tutorials {
						if int(tutorial.ID) == id {
							return tutorial, nil
						}
					}
				}
				return nil, nil
			},
		},
		"list": &graphql.Field{
			Type:        graphql.NewList(tutorialType),
			Description: "Get Tutorial List",
			Resolve: func(params graphql.ResolveParams) (interface{}, error) {
				return tutorials, nil
			},
		},
	}
	rootQuery := graphql.ObjectConfig{Name: "RootQuery", Fields: fields}

	schemaConfig := graphql.SchemaConfig{
		Query:    graphql.NewObject(rootQuery),
		Mutation: mutationType,
	}

	schema, err := graphql.NewSchema(schemaConfig)
	if err != nil {
		log.Fatalf("failed to create new schema, error: %v", err)
	}

	// Query
	query := `
		mutation {
			create(title: "Hello World") {
				title
			}
		}
	`
	params := graphql.Params{Schema: schema, RequestString: query}
	r := graphql.Do(params)
	if len(r.Errors) > 0 {
		log.Fatalf("failed to execute graphql operation, errors: %+v", r.Errors)
	}
	rJSON, _ := json.Marshal(r)
	fmt.Printf("%s \n", rJSON)

	// Query
	query = `
		{
			list {
				id
				title
			}
		}
	`
	params = graphql.Params{Schema: schema, RequestString: query}
	r = graphql.Do(params)
	if len(r.Errors) > 0 {
		log.Fatalf("failed to execute graphql operation, errors: %+v", r.Errors)
	}
	rJSON, _ = json.Marshal(r)
	fmt.Printf("%s \n", rJSON)
}
```

### 7. 并发

#### 7.1 Goroutine

> 比线程小，通常 2kB 的堆栈空间

##### 7.1.1 顺序执行

```go
package main

import (
	"fmt"
	"time"
)

func compute(value int) {
	for i := 0; i < value; i++ {
		time.Sleep(time.Second)
		fmt.Println(i)
	}
}

func main() {
	fmt.Println("Goroutine Tutorial")

	// 顺序执行compute函数,至少20s
	compute(10)
	compute(10)

	var input string
	fmt.Scanln(&input)

}
```

##### 7.1.2 异步

```go
package main

import (
	"fmt"
	"time"
)

func compute(value int) {
	for i := 0; i < value; i++ {
		time.Sleep(time.Second)
		fmt.Println(i)
	}
}

func main() {
	fmt.Println("Goroutine Tutorial")

	// 并行执行compute函数，10s
	go compute(10)
	go compute(10)

	var input string
	fmt.Scanln(&input)

}

```

##### 7.1.3 匿名 Goroutine 函数

```go
package main

import (
	"fmt"
)

func main() {
	fmt.Println("Goroutine Tutorial")

	go func() {
		fmt.Println("anonymous function")
	}()

	fmt.Scanln()

}
```

#### 7.2 Mutex

> 1. mutex 是一种互斥的机制，可以防止并发进程导致数据不一致的情况
> 2. 执行具体功能时会阻塞，直到成功获取锁之后

```go
package main

import (
	"fmt"
	"sync"
)

var (
	mutex   sync.Mutex
	balance int
)

func init() {
	balance = 1000
}

func deposit(value int, done chan bool) {
	mutex.Lock()
	fmt.Printf("Depositing %d to account with balance: %d\n", value, balance)
	balance += value
	mutex.Unlock()
	done <- true
}

func withdraw(value int, done chan bool) {
	mutex.Lock()
	fmt.Printf("Withdrawing %d to account with balance: %d\n", value, balance)
	balance -= value
	mutex.Unlock()
	done <- true
}

func main() {
	fmt.Println("Go Mutex Example")

	done := make(chan bool)
	go withdraw(700, done)
	go deposit(500, done)

	<-done
	<-done

	fmt.Printf("New Balance %d\n", balance)
}
```

#### 7.3 Channel

>

##### 7.3.1 无缓冲通道

> 1. myChannel := make(chan int) - 创建通道
> 2. channel <- value - 发送值到通道
> 3. value := <- channel - 从通道接收值

```go
package main

import (
	"fmt"
	"math/rand"
	"time"
)

func CalculateValue(c chan int) {
	value := rand.Intn(10)
	fmt.Println("Calculated Random Value: {}", value)
	time.Sleep(1000 * time.Millisecond)

	c <- value
	fmt.Println("Only Executes after another goroutine performs a receive on the channel")
}

func main() {
	fmt.Println("Go Channel Tutorial")
	valueChannel := make(chan int)
	defer close(valueChannel)

	go CalculateValue(valueChannel)
	go CalculateValue(valueChannel)

    // 只能取一个值
	values := <-valueChannel
	fmt.Println(values)
}
// Go Channel Tutorial
// Calculated Random Value: {} 1
// Calculated Random Value: {} 7
// Only Executes after another goroutine performs a receive on the channel
// 7

```

##### 7.3.2 缓冲通道

> bufferedChannel := make(chan int, 3)

```go
package main

import (
	"fmt"
	"math/rand"
	"time"
)

func CalculateValue(c chan int) {
	value := rand.Intn(10)
	fmt.Println("Calculated Random Value: {}", value)
	time.Sleep(1000 * time.Millisecond)

	c <- value
	fmt.Println("Only Executes after another goroutine performs a receive on the channel")
}

func main() {
	fmt.Println("Go Channel Tutorial")
	bufferedChannel := make(chan int, 2)
	defer close(bufferedChannel)

	go CalculateValue(bufferedChannel)
	go CalculateValue(bufferedChannel)

	values := <-bufferedChannel
	fmt.Println(values)

	time.Sleep(1000 * time.Millisecond)

    values = <-bufferedChannel
	fmt.Println(values)
}

// Go Channel Tutorial
// Calculated Random Value: {} 1
// Calculated Random Value: {} 7
// Only Executes after another goroutine performs a receive on the channel
// Only Executes after another goroutine performs a receive on the channel
// 7
// 1
```

#### 7.4 WaitGroup

> 通过阻塞 WaitGroup 任务成功执行后，再继续执行程序

##### 7.4.1 简单示例

```go
package main

import (
	"fmt"
	"sync"
)

func myFunc(waitgroup *sync.WaitGroup) {
	fmt.Println("Inside my goroutine")
	waitgroup.Done()
}

func main() {
	fmt.Println("Hello World")

	var waitgroup sync.WaitGroup
	waitgroup.Add(1)
	go myFunc(&waitgroup)
	// 阻塞main函数继续执行
	waitgroup.Wait()

	fmt.Println("Finished Execution")
}
package main

import (
	"fmt"
	"sync"
)

func myFunc(waitgroup *sync.WaitGroup) {
	fmt.Println("Inside my goroutine")
	waitgroup.Done()
}

func main() {
	fmt.Println("Hello World")

	var waitgroup sync.WaitGroup
	waitgroup.Add(1)
	go myFunc(&waitgroup)
	// 阻塞main函数继续执行
	waitgroup.Wait()

	fmt.Println("Finished Execution")
}

// Hello World
// Inside my goroutine
// Finished Execution

```

##### 7.4.2 匿名函数

```go
package main

import (
	"fmt"
	"sync"
)

func main() {
	fmt.Println("Hello World")

	var waitgroup sync.WaitGroup
	waitgroup.Add(1)
	go func() {
		fmt.Println("Inside my goroutine")
		waitgroup.Done()
	}()
	// 阻塞main函数继续执行
	waitgroup.Wait()

	fmt.Println("Finished Execution")
}

// Hello World
// Inside my goroutine
// Finished Execution

```

##### 7.4.3 真实例子

```go
package main

import (
	"fmt"
	"log"
	"net/http"
	"sync"
)

var urls = []string{
	"https://google.com",
	"https://tutorialedge.net",
	"https://twitter.com",
}

func fetch(url string, wg *sync.WaitGroup) (string, error) {
	resp, err := http.Get(url)
	if err != nil {
		fmt.Println(err)
		return "", err
	}
	wg.Done()
	fmt.Println(resp.Status)
	return resp.Status, nil
}

func homePage(w http.ResponseWriter, r *http.Request) {
	fmt.Println("HomePage Endpoint Hit")
	var wg sync.WaitGroup

	for _, url := range urls {
		wg.Add(1)
		go fetch(url, &wg)
	}

	wg.Wait()
	fmt.Println("Returning Response")
	fmt.Fprintf(w, "Responses")
}

func handleRequests() {
	http.HandleFunc("/", homePage)
	log.Fatal(http.ListenAndServe(":8081", nil))
}

func main() {
	handleRequests()
}

```

### 8. Redis 使用

#### 8.1 Set/Get 操作

```go
package main

import (
	"fmt"

	"github.com/go-redis/redis"
)

func main() {
	fmt.Println("Go Redis Tutorial")

	client := redis.NewClient(&redis.Options{
		Addr:     "localhost:6379",
		Password: "",
		DB:       0,
	})

	pong, err := client.Ping().Result()
	fmt.Println(pong, err)

	// 1. set操作，设置一个数值，且不超时
	err = client.Set("name", "yuchou", 0).Err()
	if err != nil {
		fmt.Println(err)
	}

	// 2. get操作
	val, err := client.Get("name").Result()
	if err != nil {
		fmt.Println(err)
	}
	fmt.Println(val)
}

// Go Redis Tutorial
// PONG <nil>
// yuchou
```

#### 8.2 存储复杂数据

```go
package main

import (
	"encoding/json"
	"fmt"

	"github.com/go-redis/redis"
)

type Author struct {
	Name string `json:"name"`
	Age  int    `json:"age"`
}

func main() {
	fmt.Println("Go Redis Tutorial")

	client := redis.NewClient(&redis.Options{
		Addr:     "localhost:6379",
		Password: "",
		DB:       0,
	})

	json, err := json.Marshal(Author{Name: "yuchou", Age: 25})
	if err != nil {
		fmt.Println(err)
	}

	err = client.Set("id1234", json, 0).Err()
	if err != nil {
		fmt.Println(err)
	}

	val, err := client.Get("id1234").Result()
	if err != nil {
		fmt.Println(err)
	}
	fmt.Println(val)
}

// Go Redis Tutorial
// {"name":"yuchou","age":25}
```

## Part4 - 测试篇

### 1. 测试入门

#### 1.1 main.go

```go
package main

import "fmt"

func Calculate(x int) (result int) {
	result = x + 2
	return result
}

func main() {
	fmt.Println("Hello World")
}
```

#### 1.2 main_test.go

##### 1.2.1 简单示例

```go
package main

import "testing"

func Test(t *testing.T) {
	if Calculate(2) != 4 {
		t.Error("Expected 2 + 2 to equal 4")
	}

}

```

##### 1.2.2 简单示例(数据驱动测试)

```go
package main

import "testing"

func Test(t *testing.T) {
	tests := []struct {
		input    int
		expected int
	}{
		{2, 4},
		{-1, 1},
		{0, 2},
		{-5, -3},
		{99999, 100001},
	}
	for _, test := range tests {
		if output := Calculate(test.input); output != test.expected {
			t.Error("Test Failed: {} inputted, {} expected, recieved: {}", test.input, test.expected, output)
		}
	}
}
```

#### 1.3 运行

```shell
$ go test
PASS
ok      github.com/yuchou87/learning-golang/04-tests    0.002s

$ go test -v
=== RUN   Test
--- PASS: Test (0.00s)
PASS
ok      github.com/yuchou87/learning-golang/04-tests    0.001s

# 覆盖率结果
$ go test -cover
PASS
coverage: 66.7% of statements
ok      github.com/yuchou87/learning-golang/04-tests    0.002s

# 覆盖率报告
$ go test -coverprofile=coverage.out
PASS
coverage: 66.7% of statements
ok      github.com/yuchou87/learning-golang/04-tests    0.002s

# 覆盖率报告(html)
$ go tool cover -html=coverage.out
HTML output written to /tmp/cover483288136/coverage.html
```

### 2. 高级测试

#### 2.1 数据驱动测试

> 参考 strings 包的 strings_test.go 测试代码

```go
type IndexTest struct {
    s   string
    sep string
    out int
}

var lastIndexTests = []IndexTest{
    {"", "", 0},
    {"", "a", -1},
    {"", "foo", -1},
    {"fo", "foo", -1},
    {"foo", "foo", 0},
    {"foo", "f", 0},
    {"oofofoofooo", "f", 7},
    {"oofofoofooo", "foo", 7},
    {"barfoobarfoo", "foo", 9},
    {"foo", "", 3},
    {"foo", "o", 2},
    {"abcABCabc", "A", 3},
    {"abcABCabc", "a", 6},
}
```

#### 2.2 使用 testdata 目录

> 标准库 src/archive/tar 内的 testdata 目录，如 reader_test.go

```go
func TestReader(t *testing.T) {
    vectors := []struct {
        file    string    // Test input file
        headers []*Header // Expected output headers
        chksums []string  // MD5 checksum of files, leave as nil if not checked
        err     error     // Expected error to occur
    }{{
        file: "testdata/gnu.tar",
        headers: []*Header{{
            Name:     "small.txt",
            Mode:     0640,
            Uid:      73025,
            Gid:      5000,
            Size:     5,
            ModTime:  time.Unix(1244428340, 0),
            Typeflag: '0',
            Uname:    "dsymonds",
            Gname:    "eng",
            Format:   FormatGNU,
        }, {
            Name:     "small2.txt",
            Mode:     0640,
            Uid:      73025,
            Gid:      5000,
            Size:     11,
            ModTime:  time.Unix(1244436044, 0),
            Typeflag: '0',
            Uname:    "dsymonds",
            Gname:    "eng",
            Format:   FormatGNU,
        }},
        chksums: []string{
            "e38b27eaccb4391bdec553a7f3ae6b2f",
            "c65bd2e50a56a2138bf1716f2fd56fe9",
        },
  },
  // more test cases
```

#### 2.3 Mock HTTP 请求

```go
package main_test

import (
    "fmt"
    "io"
    "io/ioutil"
    "net/http"
    "net/http/httptest"
    "testing"
)

func TestHttp(t *testing.T) {
  //
    handler := func(w http.ResponseWriter, r *http.Request) {
    // here we write our expected response, in this case, we return a
    // JSON string which is typical when dealing with REST APIs
        io.WriteString(w, "{ \"status\": \"expected service response\"}")
    }

    req := httptest.NewRequest("GET", "https://tutorialedge.net", nil)
    w := httptest.NewRecorder()
    handler(w, req)

    resp := w.Result()
    body, _ := ioutil.ReadAll(resp.Body)

    fmt.Println(resp.StatusCode)
    fmt.Println(resp.Header.Get("Content-Type"))
    fmt.Println(string(body))
}
```

#### 2.4 单独保存测试用例

> 可以避免循环导入

#### 2.5 区分单元测试和集成测试

> 1. 大型项目过程中，如存在单元测试和集成测试，应做好区分
> 2. 集成测试用例命名\*\_integration_test.go，且文件头部增加 // +build integration 标记

##### 2.5.1 main_integration_test.go

```go
// +build integration

package main_test

import (
    "fmt"
    "testing"
)

func TestMainIntegration(t *testing.T) {
    fmt.Println("My Integration Test")
}
```

##### 2.5.2 运行

```shell
$ go test -tags=integration
```

### 3. 基准测试

#### 3.1 简单示例

##### 3.1.1 main.go

```go
package main

import (
	"fmt"
)

func Calculate(x int) (result int) {
	result = x + 2
	return result
}

func main() {
	fmt.Println("Hello World")
}

```

##### 3.1.2 main_test.go

```go
package main

import (
	"testing"
)

func BenchmarkCalculate(b *testing.B) {
	for i := 0; i < b.N; i++ {
		Calculate(2)
	}
}

```

##### 3.1.3 运行

```shell
$ go test -bench=.
goos: linux
goarch: amd64
pkg: github.com/yuchou87/learning-golang/04-tests
BenchmarkCalculate-4    2000000000               0.79 ns/op
PASS
ok      github.com/yuchou87/learning-golang/04-tests    1.669s
```

#### 3.2 指定运行

> -run 标志可以采用正则表达式，过滤测试用例

##### 3.2.1 main_test.go

```go
package main

import (
    "fmt"
    "testing"
)

func TestCalculate(t *testing.T) {
    fmt.Println("Test Calculate")
    expected := 4
    result := Calculate(2)
    if expected != result {
        t.Error("Failed")
    }
}

func BenchmarkCalculate(b *testing.B) {
    for i := 0; i < b.N; i++ {
        Calculate(2)
    }
}

func TestOther(t *testing.T) {
    fmt.Println("Testing something else")
    fmt.Println("This shouldn't run with -run=calc")
}
```

##### 3.2.2 运行

```shell
# 匹配Calculate测试用例
$ go test -run=Calculate -bench=.
Test Calculate
goos: linux
goarch: amd64
pkg: github.com/yuchou87/learning-golang/04-tests
BenchmarkCalculate-4    2000000000               0.40 ns/op
PASS
ok      github.com/yuchou87/learning-golang/04-tests    0.837s


# 匹配TestCalculate和BenchmarkCalculate两个测试用例，使用Calc标记
$ go test -run=Calc -bench=.
Test Calculate
goos: linux
goarch: amd64
pkg: github.com/yuchou87/learning-golang/04-tests
BenchmarkCalculate-4    2000000000               0.40 ns/op
PASS
ok      github.com/yuchou87/learning-golang/04-tests    0.837s

# 匹配BenchmarkCalculate测试用例，使用Bench标记
$ go test -run=Bench -bench=.
goos: linux
goarch: amd64
pkg: github.com/yuchou87/learning-golang/04-tests
BenchmarkCalculate-4    2000000000               0.40 ns/op
PASS
ok      github.com/yuchou87/learning-golang/04-tests    0.837s
```

#### 3.3 复杂度

##### 3.3.1 main_test.go

```go
package main

import (
	"testing"
)

func benchmarkCalculate(input int, b *testing.B) {
	for n := 0; n < b.N; n++ {
		Calculate(input)
	}
}

func BenchmarkCalculate100(b *testing.B)         { benchmarkCalculate(100, b) }
func BenchmarkCalculateNegative100(b *testing.B) { benchmarkCalculate(-100, b) }
func BenchmarkCalculateNegative1(b *testing.B)   { benchmarkCalculate(-1, b) }

```

##### 3.3.2 运行

```shell
$ go test -run=Bench -bench=.
goos: linux
goarch: amd64
pkg: github.com/yuchou87/learning-golang/04-tests
BenchmarkCalculate100-4                 2000000000               0.79 ns/op
BenchmarkCalculateNegative100-4         2000000000               0.79 ns/op
BenchmarkCalculateNegative1-4           2000000000               0.80 ns/op
PASS
ok      github.com/yuchou87/learning-golang/04-tests    5.005s
```

### 4. 使用 Testify

#### 4.1 简单示例

##### 4.1.1 main_test.go

```go
package main

import (
	"testing"

	"github.com/stretchr/testify/assert"
)

func TestCalculate(t *testing.T) {
	assert.Equal(t, Calculate(2), 4)
}
```

##### 4.1.2 运行

```shell
$ go test -v
=== RUN   TestCalculate
--- PASS: TestCalculate (0.00s)
PASS
ok      github.com/yuchou87/learning-golang/04-tests    0.003s
```

#### 4.2 其他判断条件

> NotEqual、NotNil、Nil 等

```go
func TestStatusNotDown(t *testing.T) {
  assert.NotEqual(t, status, "down")
}
```

#### 4.3 结合数据驱动测试

```go
package main

import (
	"testing"

	"github.com/stretchr/testify/assert"
)

func TestCalculate(t *testing.T) {
	assert := assert.New(t)

	var tests = []struct {
		input    int
		expected int
	}{
		{2, 4},
		{-1, 1},
		{0, 2},
		{-5, -3},
		{99999, 100001},
	}

	for _, test := range tests {
		assert.Equal(Calculate(test.input), test.expected)
	}
}

```

#### 4.4 Mock 示例

##### 4.4.1 main.go

```go
package main

import (
    "fmt"
)

// MessageService handles notifying clients they have
// been charged
type MessageService interface {
    SendChargeNotification(int) error
}

// SMSService is our implementation of MessageService
type SMSService struct{}

// MyService uses the MessageService to notify clients
type MyService struct {
    messageService MessageService
}

// SendChargeNotification notifies clients they have been
// charged via SMS
// This is the method we are going to mock
func (sms SMSService) SendChargeNotification(value int) error {
    fmt.Println("Sending Production Charge Notification")
    return nil
}

// ChargeCustomer performs the charge to the customer
// In a real system we would maybe mock this as well
// but here, I want to make some money every time I run my tests
func (a MyService) ChargeCustomer(value int) error {
    a.messageService.SendChargeNotification(value)
    fmt.Printf("Charging Customer For the value of %d\n", value)
    return nil
}

// A "Production" Example
func main() {
    fmt.Println("Hello World")

    smsService := SMSService{}
    myService := MyService{smsService}
    myService.ChargeCustomer(100)
}
```

##### 4.4.2 main_test.go

```go
package main

import (
    "fmt"
    "testing"

    "github.com/stretchr/testify/mock"
)

// smsServiceMock
type smsServiceMock struct {
    mock.Mock
}

// Our mocked smsService method
func (m *smsServiceMock) SendChargeNotification(value int) bool {
    fmt.Println("Mocked charge notification function")
    fmt.Printf("Value passed in: %d\n", value)
  // this records that the method was called and passes in the value
  // it was called with
  args := m.Called(value)
  // it then returns whatever we tell it to return
  // in this case true to simulate an SMS Service Notification
  // sent out
    return args.Bool(0)
}

// we need to satisfy our MessageService interface
// which sadly means we have to stub out every method
// defined in that interface
func (m *smsServiceMock) DummyFunc() {
    fmt.Println("Dummy")
}

// TestChargeCustomer is where the magic happens
// here we create our SMSService mock
func TestChargeCustomer(t *testing.T) {
    smsService := new(smsServiceMock)

  // we then define what should be returned from SendChargeNotification
  // when we pass in the value 100 to it. In this case, we want to return
  // true as it was successful in sending a notification
    smsService.On("SendChargeNotification", 100).Return(true)

  // next we want to define the service we wish to test
  myService := MyService{smsService}
  // and call said method
    myService.ChargeCustomer(100)

  // at the end, we verify that our myService.ChargeCustomer
  // method called our mocked SendChargeNotification method
    smsService.AssertExpectations(t)
}
```

#### 4.5 参考资料

> 1. https://github.com/vektra/mockery
> 2. https://github.com/stretchr/testify
> 3. https://github.com/jaytaylor/mockery-example
> 4. https://tutorialedge.net/golang/improving-your-tests-with-testify-go/
