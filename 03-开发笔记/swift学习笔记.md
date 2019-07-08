

# 第一部分：Swift基础

## 第1章：编码核心和Playground基础

## 第2章：表达式、变量和常量

## 第3章：类型与操作

## 第4章：控制流程基础

## 第5章：高级控制流程

## 第6章：函数

## 第7章：可选值

# 第二部分：集合类型

## 第8章：数组

## 第9章：字典

## 第10章：闭包的集合迭代

### 闭包的定义

#### 定义示例1

```swift
var multiplyClosure: (Int, Int) -> Int

multiplyClosure = { (a: Int, b: Int) -> Int in
				  	return a * b
				  }
let result = multiplyClosure(4, 2)
print(result)
```

#### 定义示例2(去掉return)

```swift
var multiplyClosure: (Int, Int) -> Int

multiplyClosure = { (a: Int, b: Int) -> Int in
				  	a * b
				  }
let result = multiplyClosure(4, 2)
print(result)
```

#### 定义示例3(去掉类型)

```swift
var multiplyClosure: (Int, Int) -> Int

multiplyClosure = { (a, b) in
				  	a * b
				  }
let result = multiplyClosure(4, 2)
print(result)
```

#### 定义示例4(使用参数)

```swift
var multiplyClosure: (Int, Int) -> Int

multiplyClosure = {
				  	$0 * $1
				  }
let result = multiplyClosure(4, 2)
print(result)
```

> 参数默认以0起步

#### 定义示例5(无参和无返回值)

```swift
let voidClosure: () -> Void = {
	print("Swift Apprentice is awesome!")
}

voidClosure()
```

### 闭包与函数的区别

#### 闭包示例

```swift
func operateOnNumbers(_ a: Int, _ b: Int,
					 operation: (Int, Int) -> Int) -> Int {
	let result = operation(a, b)
	print(result)
	return result
}

let addClosure = { (a: Int, b: Int) in
				 	a + b
				 }
let result = operateOnNumbers(4, 2, operation: addClosure)
print(result)
```

#### 函数示例

```swift
func operateOnNumbers(_ a: Int, _ b: Int,
					 operation: (Int, Int) -> Int) -> Int {
	let result = operation(a, b)
	print(result)
	return result
}
func addFunction(_ a: Int, _ b: Int) -> Int {
	return a + b
}
let result = operateOnNumbers(4, 2, operation: addFunction)
print(result)
```

> 闭包可以认为是一种轻量级的函数

#### 闭包的4种调用方法

```swift
func operateOnNumbers(_ a: Int, _ b: Int,
					 operation: (Int, Int) -> Int) -> Int {
	let result = operation(a, b)
	print(result)
	return result
}

print(operateOnNumbers(4, 2, operation: { (a: Int, b: Int) -> Int in return a + b}))

print(operateOnNumbers(4, 2, operation: { $0 + $1 }))

print(operateOnNumbers(4, 2, operation: +))

print(operateOnNumbers(4, 2) {$0 + $1})
```

### 闭包的作用域

```swift
var counter = 0
let incrementCounter = {
	counter += 1
}

incrementCounter()
incrementCounter()
incrementCounter()
incrementCounter()
incrementCounter()
print(counter)			//5
```

> 闭包和变量被定义在相同的作用域范围

```swift
func countingClosure() -> (() -> Int) {
	var counter = 0
	let incrementCounter: () -> Int = {
		counter += 1
		return counter
	}
	return incrementCounter
}

let counter1 = countingClosure()
let counter2 = countingClosure()

print(counter1())	//1
print(counter2())	//1
print(counter1())	//2
print(counter1())	//3
print(counter2())	//2
```

> 闭包可以使用函数内定义的变量

### 闭包与排序

#### 数组排序

```swift
let names = ["ZZZZZZZ", "BB", "A", "CCCCC", "EEEEE"]
print(names.sorted())		//["A", "BB", "CCCCC", "EEEEE", "ZZZZZZZ"]
```

#### 闭包排序

```swift
let names = ["ZZZZZZZ", "BB", "A", "CCCCC", "EEEEE"]
var result = names.sorted {
	$0.characters.count > $1.characters.count
}

print(result)			//["ZZZZZZZ", "CCCCC", "EEEEE", "BB", "A"]
```

### 闭包与迭代器

#### filter

```swift
var prices = [1.5, 10, 4.99, 2.30, 8.19]

let largePrices = prices.filter {
	return $0 > 5
}

print(largePrices)		//[10.0, 8.1899999999999995]
```

> 1. 默认filter会生成一个新的数组，原素组不会被修改
> 2. func filter(_ isIncluded: Element -> Bool) -> [Element]，接受一个参数返回一个Bool类型的数据

#### map

```swift
var prices = [1.5, 10, 4.99, 2.30, 8.19]

var salePrices = prices.map {
	return $0 * 0.9
}

print(salePrices)		//[1.3500000000000001, 9.0, 4.4910000000000005, 2.0699999999999998, 7.3709999999999996]
```

#### reduce

```swift
var prices = [1.5, 10, 4.99, 2.30, 8.19]

let sum = prices.reduce(0) {
	return $0 + $1
}

print(sum)			//26.98
```

> 1. 默认需要两个值，一个是当前值和一个元素的数组
> 2. 初始化值为0

```swift
let stock = [1.5: 5, 10: 2, 4.99: 20, 2.30: 5, 8.19: 30]

let stocksum = stock.reduce(0) {
	return $0 + $1.key * Double($1.value)
}

print(stocksum)		//384.5
```

# 第三部分：创建属于你的数据类型

## 第11章：结构体(值类型)

### 你的第一个结构体

```swift
struct Location {
	let x: Int
	let y: Int
}

let storeLocation = Location(x: 2,y: 4)
print(storeLocation.x)		//2
print(storeLocation.y)		//4
```

> 1. 结构体struct关键字。结构体内所有成员都是属性，可以是变量也可以是常量
> 2. 使用结构体是，需要先初始化，并设置属性值

### 访问成员

```swift
struct DeliveryArea {
	var range: Double
	let center: Location
}

var storeArea = DeliveryArea(range: 4, center:storeLocation)
print(storeArea.range)		//4.0
print(storeArea.center)		//Location(x: 2, y: 4)
print(storeArea.center.x)	//2
print(storeArea.center.y)	//4

storeArea.range = 250
print(storeArea.range)		//250.0
```

#### 结构体示例1(属性为变量/常量)

```swift
import Foundation

struct Location {
	let x: Int
	let y: Int
}

struct DeliveryArea {
	var range: Double
	let center: Location
}

func distance(from source: (x: Int, y: Int), to target: (x: Int, y: Int)) -> Double {
	let distanceX = Double(source.x - target.x)
	let distanceY = Double(source.y - target.y)
	return sqrt(distanceX * distanceX + distanceY * distanceY)
}

func isInDeliveryRange(_ location: Location) -> Bool {
	for area in areas {
		let distanceToStore = distance(from: (area.center.x, area.center.y),
									  to: (location.x, location.y))
		if distanceToStore < area.range {
			return true
		}
	}
	return false
}

let areas = [
	DeliveryArea(range: 2.5, center: Location(x: 2, y: 4)),
	DeliveryArea(range: 4.5, center: Location(x: 9, y: 7))
]

let customterLocation1 = Location(x: 8, y: 1)
let customterLocation2 = Location(x: 5, y: 5)

print(isInDeliveryRange(customterLocation1))	//false
print(isInDeliveryRange(customterLocation2))	//true
```

#### 结构体示例2(属性为函数)

```swift
import Foundation

struct Location {
	let x: Int
	let y: Int
}

struct DeliveryArea {
	var range: Double
	let center: Location
	
	func contains(_ location: Location) -> Bool {
		let distanceFromCenter = distance(from: (center.x, center.y),
										 to: (location.x, location.y))
		return distanceFromCenter < range
	}
}

func distance(from source: (x: Int, y: Int), to target: (x: Int, y: Int)) -> Double {
	let distanceX = Double(source.x - target.x)
	let distanceY = Double(source.y - target.y)
	return sqrt(distanceX * distanceX + distanceY * distanceY)
}

let area = DeliveryArea(range: 4.5, center: Location(x: 5, y: 5))
let customerLocation = Location(x: 2, y:2)

print(area.contains(customerLocation))		//true
```

> 本示例中的结构体定义了一个函数

### 结构体作为值

#### 一般类型作为值赋值

```swift
var a = 5
var b = a

print(a)		//5
print(b)		//5

a = 10
print(a)		//10
print(b)		//5
```

#### 结构体作为值赋值

```swift
struct Location {
	let x: Int
	let y: Int
}

struct DeliveryArea {
	var range: Double
	let center: Location
}

var area1 = DeliveryArea(range: 2.5, center: Location(x: 2, y: 4))
var area2 = area1

print(area1.range)		//2.5
print(area2.range)		//2.5

area1.range = 4
print(area1.range)		//4.0
print(area2.range)		//2.5
```

> 1. 把area1赋值给area2，只是在变量定义时的值相同
> 2. 当area1的值发生改变后，area2不会被同步修改

### 无处不在的结构体

```swift
public struct Int : SignedInteger, Comparable, Equatable {
// …
}
```

> 诸如Int，Double，String，Bool，Array和Dictionary都是以结构体的方式定义的

### 符合协议

```swift
public struct Int : SignedInteger, Comparable, Equatable {
// …
}
```

> Int类型定义时，需遵守SignedInteger，Comparable，Equatable协议

```swift
public protocol CustomStringConvertible {
/// A textual representation of this instance.
	public var description: String { get }
}

struct Location {
	let x: Int
	let y: Int
}

struct DeliveryArea: CustomStringConvertible {
	var range: Double
	let center: Location
	var description: String {
		return "Area with range: \(range),location: x: \(center.x) - y: \(center.y)"
	}
	
	func contains(_ location: Location) -> Bool {
		let distanceFromCenter = distance(from: (center.x, center.y),
										 to: (location.x, location.y))
		return distanceFromCenter < range
	}
}

func distance(from source: (x: Int, y: Int), to target: (x: Int, y: Int)) -> Double {
	let distanceX = Double(source.x - target.x)
	let distanceY = Double(source.y - target.y)
	return sqrt(distanceX * distanceX + distanceY * distanceY)
}
```

> DeliveryArea必须要有CustomStringConvertible，且要定义description属性

## 第12章：属性

### 可存储属性

```swift
struct Contact {
	var fullName: String
	var emailAddress: String
	var type = "Friend"
}

var person = Contact(fullName: "yuchou",
					emailAddress: "xfufo@qq.com", type: "Friend")

print(person.fullName)			//yuchou
print(person.emailAddress)		//xfufo@qq.com

person.fullName = "zouyu"
print(person.fullName)			//zouyu
```

> 1. 可以为struct指定默认值
> 2. 属性可以是常量，也可以是变量

### 可计算属性

#### 只读计算属性

```swift
import Foundation

struct TV {
	var height: Double
	var width: Double
	
	var diagonal: Int {
		let result = sqrt(height * height + width * width)
		let roundedResult = result.rounded()		//四舍五入
		
		return Int(roundedResult)
	}
}

var tv = TV(height: 53.93, width: 95.87)
print(tv.diagonal)		//110

tv.width = tv.height
print(tv.diagonal)		//76
```

#### 读写计算属性

```swift
import Foundation

struct TV {
	var height: Double
	var width: Double
	
	var diagonal: Int {
		get {
			let result = sqrt(height * height + width * width)
			let roundedResult = result.rounded()		//四舍五入
		
			return Int(roundedResult)
		}
		
		set {
			let ratioWidth = 16.0
			let ratioHeight = 9.0
			
			height = Double(newValue) * ratioHeight / sqrt(ratioWidth * ratioWidth + ratioHeight * ratioHeight)
			width = height * ratioWidth / ratioHeight
		}
	}
}

var tv = TV(height: 53.93, width: 95.87)
print(tv.diagonal)		//110

tv.width = tv.height	
print(tv.diagonal)		//76

tv.diagonal = 70
print(tv.height)		//34.3182867742791
print(tv.width)			//61.0102875987185
```

> 1. 如果struct只提供读操作，可以不设置get方法
> 2. newValue的值是tv.diagonal=70的赋值操作
> 3. diagonal属性不支持TV(height: 53.93, width: 95.87, diagonal: 90)指定参数

### 类型属性

```swift
import Foundation

struct Level {
	static var highestLevel = 1
	let id: Int
	var boss: String
	var unlocked: Bool
}

let level1 = Level(id: 1, boss: "yuchou", unlocked: true)
let level2 = Level(id: 2, boss: "zouyu", unlocked: false)

print(level1)		//Level(id: 1, boss: "yuchou", unlocked: true)
print(level2)		//Level(id: 2, boss: "zouyu", unlocked: false)

let highestLevel = Level.highestLevel
print(highestLevel)		//1
```

> 任何地方都是可以访问类型属性(static)，但只能通过范围改类型本身

### 属性检查

```swift
struct Level {
	static var highestLevel = 1
	let id: Int
	var boss: String
	var unlocked: Bool {
		didSet {
			if unlocked && id > Level.highestLevel {
				Level.highestLevel = id
			}
		}
	}
}

var level1 = Level(id: 1, boss: "yuchou", unlocked: false)
var level2 = Level(id: 2, boss: "yuchou", unlocked: false)
print(Level.highestLevel)		//1

level2.unlocked = true

print(Level.highestLevel)		//2
```

> 1. willSet和didSet仅适用于变量
> 2. willSet和didSet一般在初始化实例之后调用才生效

```swift
struct LightBulb {
	static let maxCurrent = 40
	var current = 0 {
		didSet {
			if current > LightBulb.maxCurrent {
				print("Current too high, falling back to previous setting.")
			}
		}
	}
}

var light = LightBulb()
light.current = 50				//Current too high, falling back to previous setting.		
print(LightBulb.maxCurrent)		//40

light.current = 40
print(LightBulb.maxCurrent)		//40
```

### Lazy 属性

```swift
import Foundation

struct Circle {
	lazy var pi = {
		return ((4.0 * atan(1.0 / 5.0)) - atan(1.0 / 239.0)) * 4.0
	}()
	
	var radius = 0.0
	var circumference: Double {
		mutating get {
			return pi * radius * 2
		}
	}
	
	init (radius: Double) {
		self.radius = radius
	}
}

var circle = Circle(radius: 5)
let circumference = circle.circumference
print(circumference)			//31.4159265358979

var circle1 = Circle(radius: 10)
let circumference1 = circle1.circumference
print(circumference1)			//62.8318530717959
```

> 1. 首次访问时，才会触发改计算方式
> 2. Lazy属性必须是一个变量

## 第13章：方法

### 方法回顾

```swift
var numbers = [1, 2, 3]
numbers.removeLast()
print(numbers)				//[1, 2]
```

### 转换一个函数为方法

```swift
let months = ["January", "February", "March",
			  "April", "May", "June",
			  "July", "August", "September",
			  "October", "November", "December"]

struct SimpleDate {
	var month: String
	
	func monthsUntilWinterBreak(from date: SimpleDate) -> Int {
		return months.index(of: "December")! - months.index(of: date.month)!
	}
}

let date = SimpleDate(month: "October")
let monthsLeft = date.monthsUntilWinterBreak(from: date)
print(monthsLeft)			//2
```

### self介绍

```swift
let months = ["January", "February", "March",
			  "April", "May", "June",
			  "July", "August", "September",
			  "October", "November", "December"]

struct SimpleDate {
	var month: String
	
	func monthsUntilWinterBreak() -> Int {
		return months.index(of: "December")! - months.index(of: self.month)!
	}
}

let date = SimpleDate(month: "October")
let monthsLeft = date.monthsUntilWinterBreak()
print(monthsLeft)			//2
```

>结构体内才能使用self

### init介绍

```swift
let months = ["January", "February", "March",
			  "April", "May", "June",
			  "July", "August", "September",
			  "October", "November", "December"]

struct SimpleDate {
	var month: String
	
	init() {
		month = "January"
	}
	
	func monthsUntilWinterBreak() -> Int {
		return months.index(of: "December")! - months.index(of: month)!
	}
}

let date = SimpleDate()
let monthsLeft = date.monthsUntilWinterBreak()
print(monthsLeft)
```

> 1. init()定义不需要func关键字
> 2. init()如函数一样，需要提供参数列表，可以是空
> 3. init()主要为结构体内的可存储变量赋值
> 4. init()不返回任何值

```swift
let months = ["January", "February", "March",
			  "April", "May", "June",
			  "July", "August", "September",
			  "October", "November", "December"]

struct SimpleDate {
	var month: String
	var day: Int
	
	init(month: String, day: Int) {
		self.month = month
		self.day = day
	}
	
	func monthsUntilWinterBreak() -> Int {
		return months.index(of: "December")! - months.index(of: self.month)!
	}
}

let date = SimpleDate(month: "February", day: 14)
print(date.month)		//February
print(date.day)			//14
```

### mutating方法介绍

```swift
let months = ["January", "February", "March",
			  "April", "May", "June",
			  "July", "August", "September",
			  "October", "November", "December"]

struct SimpleDate {
	var month: String
	var day: Int
	
	init(month: String, day: Int) {
		self.month = month
		self.day = day
	}
	
	mutating func advance() {
		day += 1
	}
	
	func monthsUntilWinterBreak() -> Int {
		return months.index(of: "December")! - months.index(of: self.month)!
	}
}

var date = SimpleDate(month: "February", day: 14)
print(date.month)		//February
print(date.day)			//14
date.advance()			
print(date.day)			//15
date.advance()		
print(date.day)			//16
```

> 1. mutating关键字使得方法可以修改结构体内的变量值
> 2. mutating方法不能使用常量定义

### 类型方法

```swift
struct Math {
	static func factorial(of number: Int) -> Int {
		return (1...number).reduce(1, *)
	}
}

let factorial = Math.factorial(of: 6)
print(factorial)				//720

var m = Math()					//错误使用方法
print(m.factorial(of: 6))
```

> 类型方法，不需要实例化，就能使用

### 扩展已存在的结构体

```swift
struct SimpleDate {
	var month: String
	var day: Int
}

extension SimpleDate {
	init() {
		month = "March"
		day = 1
	}
}

let defaultDay = SimpleDate()
print(defaultDay)				//SimpleDate(month: "March", day: 1)
let childrensDay = SimpleDate(month: "May", day: 5)
print(childrensDay)				//SimpleDate(month: "May", day: 5)
```

## 第14章：类(引用类型)

### struct和class的区别

> 1. class必须要初始化(init)，而struct可以不用初始化
> 2. class是引用类型，而struct是值类型
> 3. class使用heap，而struct使用stack

```swift
class Person {
	var firstName: String
	var lastName: String
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
	
	var fullName: String {
		return "\(firstName) \(lastName)"
	}
}

let john = Person(firstName: "yu", lastName: "zou")
print(john.fullName)		//yu zou
```

### 引用类型

```swift
class Person {
	var name: String
	init(name: String) {
		self.name = name
	}
}

var var1 = Person(name: "John")
var var2 = var1
print(var1.name)		//John
print(var2.name)		//John
var1.name = "John1"
print(var1.name)		//John1
print(var2.name)		//John1
```

>引用类型，修改var1的name，var2的name也会发生改变，因为它们引用的是同一块内存的位置

```swift
struct Person {
	var name: String
}

var var1 = Person(name: "John")
var var2 = var1
print(var1.name)		//John
print(var2.name)		//John
var1.name = "John1"
print(var1.name)		//John1
print(var2.name)		//John
```

>值类型，修改var1的name，不会修改到var2的name，因为var2只是var1的一份拷贝

### 方法&可变性

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Student {
	var firstName: String
	var lastName: String
	var grades: [Grade] = []
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
	}
}

let jane = Student(firstName: "Jane", lastName: "Appleseed")
let history = Grade(letter: "B", points: 9.0, credits: 3.0)
var math = Grade(letter: "A", points: 16.0, credits: 4.0)

jane.recordGrade(history)
jane.recordGrade(math)
print(jane.grades)	//[TempCode.Grade(letter: "B", points: 9.0, credits: 3.0), TempCode.Grade(letter: "A", points: 16.0, credits: 4.0)]
```

### 可变性与常量

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Student {
	var firstName: String
	var lastName: String
	var grades: [Grade] = []
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
	}
}

let jane = Student(firstName: "Jane", lastName: "Appleseed")
jane = Student(firstName: "John", lastName: "Appleseed")	//常量修改会报错
```

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Student {
	var firstName: String
	var lastName: String
	var grades: [Grade] = []
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
	}
}

var jane = Student(firstName: "Jane", lastName: "Appleseed")
jane = Student(firstName: "John", lastName: "Appleseed")
print(jane.firstName)		//John
```

> class实例为常量，是不允许被修改的。如需修改，则使用变量

### 理解state和side effects

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Student {
	var firstName: String
	var lastName: String
	var grades: [Grade] = []
	var credits = 0.0
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
		credits += grade.credits
	}
}

let jane = Student(firstName: "Jane", lastName: "Appleseed")
let history = Grade(letter: "B", points: 9.0, credits: 3.0)
var math = Grade(letter: "A", points: 16.0, credits: 4.0)

jane.recordGrade(history)
jane.recordGrade(math)
print(jane.credits)				//7.0

math = Grade(letter: "A", points: 20.0, credits: 5.0)
jane.recordGrade(math)

print(jane.credits)				//12.0
```

### 扩展class

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Student {
	var firstName: String
	var lastName: String
	var grades: [Grade] = []
	var credits = 0.0
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
		credits += grade.credits
	}
}

extension Student {
	var fullName: String {
		return "\(firstName) \(lastName)"
	}
}

let jane = Student(firstName: "Jane", lastName: "Appleseed")
print(jane.fullName)		//Jane Appleseed
```

### 什么时候使用class和struct

> 1. 值或对象，如一个时间范围，使用struct，学生是一个类，应使用class
> 2. 速度，创建较多的实例或在内存中短时间驻留的，使用struct。反之使用class
> 3. 极简理论，数据不改变或少量数据存储的，使用struct，反之使用class

## 第15章：高级类

### 继承(inheritance)

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Person {
	var firstName: String
	var lastName: String
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
}

class Student: Person {
	var grades: [Grade] = []
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
	}
}

let john = Person(firstName: "yu", lastName: "chou")
let jane = Student(firstName: "yu", lastName: "zou")

print(john.firstName)		//yu
print(jane.firstName)		//yu

let history = Grade(letter: "B", points: 9.0, credits: 3.0)
jane.recordGrade(history)
print(jane.grades)	//[TempCode.Grade(letter: "B", points: 9.0, credits: 3.0)]
```

> 1. Swift class只能是单继承
> 2. Swift 不限制子类的深度，即可以有多级子类

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Person {
	var firstName: String
	var lastName: String
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
}

class Student: Person {
	var grades: [Grade] = []
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
	}
}

class BandMember: Student {
	var minimumPracticeTime = 2
}

class OboePlayer: BandMember {
	// This is an example of an override, which we’ll cover soon.
	override var minimumPracticeTime: Int {
	get {
		return super.minimumPracticeTime * 2
	}
	set {
		super.minimumPracticeTime = newValue / 2
	}
	}
}
```

### 多态

```swift
//  Write some awesome Swift code, or import libraries like "Foundation",
//  "Dispatch", or "Glibc"

struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Person {
	var firstName: String
	var lastName: String
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
}

class Student: Person {
	var grades: [Grade] = []
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
	}
}

class BandMember: Student {
	var minimumPracticeTime = 2
}

class OboePlayer: BandMember {
	// This is an example of an override, which we’ll cover soon.
	override var minimumPracticeTime: Int {
	get {
		return super.minimumPracticeTime * 2
	}
	set {
		super.minimumPracticeTime = newValue / 2
	}
	}
}

func phonebookName(_ person: Person) -> String {
	return "\(person.lastName), \(person.firstName)"
}

let person = Person(firstName: "Johnny", lastName: "Appleseed")
let oboePlayer = OboePlayer(firstName: "Jane", lastName: "Appleseed")

print(phonebookName(person))		//Appleseed, Johnny
print(phonebookName(oboePlayer))	//Appleseed, Jane
```

### 运行检查

> 1. as:转换成特定的类型
> 2. as?:非强制转换，一般使用if let或guard
> 3. as!:强制转换

```swift
//  Write some awesome Swift code, or import libraries like "Foundation",
//  "Dispatch", or "Glibc"

struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Person {
	var firstName: String
	var lastName: String
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
}

class Student: Person {
	var grades: [Grade] = []
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
	}
}

class BandMember: Student {
	var minimumPracticeTime = 2
}

class OboePlayer: BandMember {
	// This is an example of an override, which we’ll cover soon.
	override var minimumPracticeTime: Int {
	get {
		return super.minimumPracticeTime * 2
	}
	set {
		super.minimumPracticeTime = newValue / 2
	}
	}
}

func phonebookName(_ person: Person) -> String {
	return "\(person.lastName), \(person.firstName)"
}

let person = Person(firstName: "Johnny", lastName: "Appleseed")
let oboePlayer = OboePlayer(firstName: "Jane", lastName: "Appleseed")

print(phonebookName(person))
print(phonebookName(oboePlayer))

var hallMonitor = Student(firstName: "Jill", lastName: "Bananapeel")
hallMonitor = oboePlayer

//oboePlayer as Student
(oboePlayer as Student).minimumPracticeTime

//hallMonitor as? BandMember
(hallMonitor as? BandMember)?.minimumPracticeTime

//hallMonitor as! BandMember
(hallMonitor as! BandMember).minimumPracticeTime

if let hallMonitor = hallMonitor as? BandMember {
	print("This hall monitor is a band member and practices at least \(hallMonitor.minimumPracticeTime) hours per week.")
}
```

### 继承、方法和重载

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Person {
	var firstName: String
	var lastName: String
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
}

class Student: Person {
	var grades: [Grade] = []
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
	}
}

class StudentAthlete: Student {
	var failedClasses: [Grade] = []
	
	override func recordGrade(_ grade: Grade) {
		super.recordGrade(grade)
		
		if grade.letter == "F" {
			failedClasses.append(grade)
		}
	}
	
	var isEligible: Bool {
		return failedClasses.count < 1
	}
}

let jane = StudentAthlete(firstName: "jane", lastName: "jane1")
let math = Grade(letter: "A", points: 9.0, credits: 10)
let history = Grade(letter: "F", points: 1.0, credits: 1.0)
jane.recordGrade(math)
jane.recordGrade(history)
print(jane.grades)			//[TempCode.Grade(letter: "A", points: 9.0, credits: 10.0), TempCode.Grade(letter: "F", points: 1.0, credits: 1.0)]
print(jane.failedClasses)	//[TempCode.Grade(letter: "F", points: 1.0, credits: 1.0)]
print(jane.isEligible)		//false
```

### super介绍

> 1. super方法默认调用最近的一个父类的方法
> 2. super方法需要定义在override之后，否则有无法使用

### 保护继承

```swift
final class Student: Person {
  //...
}
```

> final关键字可以让class，不被其它子类继承

```swift
class Student: Person {
  final func recordGrade(_ grade: Grade) {
    //...
  }
}

class StudentAthlete: Student {
  override func recordGrade(_ grade: Grade) {
    //...
  }
}
```

>final关键字可以让method，不被其它子类重载

### 继承和类初始化

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Person {
	var firstName: String
	var lastName: String
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
}

class Student: Person {
	var grades: [Grade] = []
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
	}
}

class StudentAthlete: Student {
	var sports: [String]
	
	init(firstName: String, lastName: String, sports: [String]) {
		self.sports = sports
		super.init(firstName: firstName, lastName: lastName)
	}
}

let jane = StudentAthlete(firstName: "j", lastName: "ane", sports: ["pingpong"])
print(jane.firstName)		//j
print(jane.lastName)		//ane
print(jane.sports)			//["pingpong"]
```

>super.ini必要在初始化sports属性之后

### 两步初始化

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Person {
	var firstName: String
	var lastName: String
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
}

class Student: Person {
	var grades: [Grade] = []
	
	func recordGrade(_ grade: Grade) {
		grades.append(grade)
	}
}

class StudentAthlete: Student {
	var sports: [String]	//第一阶段，定义本地变量
	
	init(firstName: String, lastName: String, sports: [String]) {
		self.sports = sports	//第一阶段，初始化本地变量值
		let passGrade = Grade(letter: "P", points: 0.0, credits: 0.0)	//第一阶段，初始化本地变量值
		super.init(firstName: firstName, lastName: lastName)	//第二阶段，调用super.init
		recordGrade(passGrade)	//第二阶段，调用student的recordGrade方法
	}
}
```

### requested和convenience

```swift
struct Grade {
	let letter: String
	let points: Double
	let credits: Double
}

class Student {
	let firstName: String
	let lastName: String
	var grades: [Grade] = []
	
	required init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
}

class StudentAthlete: Student {
	var sports: [String]
	
	required init(firstName: String, lastName: String) {
		self.sports = sports
		super.init(firstName: firstName, lastName: lastName)
	}
}
```

```swift
class Student {
	convenience init(transfer: Student) {
	self.init(firstName: transfer.firstName, lastName: transfer.lastName)
	}
//…
}
```

### 什么时候和为什么需要子类

#### 单一原则

> 一个类只专注于一个功能

#### 强类型

```swift
class Team {
	var players: [StudentAthlete] = []
	var isEligible: Bool {
		for player in players {
			if !player.isEligible {
				return false
			}
		}
		return true
	}
}
```

#### 共享基类

```swift
class Button {
	func press() {}
}

class ImageButton: Button {
	var image: Image
}

class TextButton: Button {
	var text: String
}
```

#### 扩展性

#### 一致性

### 理解class的生命周期

#### 引用计数

> 引用计数，会随着引用的新增或删除做递增及递减，当计数为0时，则swift会清理该对象。

```swift
var someone = Person(firstName: "Johnny", lastName: "Appleseed")
// Person object has a reference count of 1 (someone variable)
var anotherSomeone: Person? = someone
// Reference count 2 (someone, anotherSomeone)
var lotsOfPeople = [someone, someone, anotherSomeone, someone]
// Reference count 6 (someone, anotherSomeone, 4 references in
lotsOfPeople)
anotherSomeone = nil
// Reference count 5 (someone, 4 references in lotsOfPeople)
lotsOfPeople = []
// Reference count 1 (someone)
someone = Person(firstName: "Johnny", lastName: "Appleseed")
// Reference count 0 for the original Person object!
// Variable someone now references a new object
```

#### deinit方法

```swift
class Person {
	deinit {
		print("\(firstName) \(lastName) is being removed from memory!")
	}
}
```

> 常用于清理其它资源、保存状态到硬盘和执行你想要的其它逻辑

### 循环引用及弱引用

#### retain cycles

```swift
class Person {
	var firstName: String
	var lastName: String
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
}

class Student: Person {
	var partner: Student?
	deinit {
		print("\(firstName) being deallocated!")
	}
}

var john: Student? = Student(firstName: "Johnny", lastName: "Appleseed")
var jane: Student? = Student(firstName: "Jane", lastName: "Appleseed")
john?.partner = jane
jane?.partner = john

john = nil	//没有执行deinit
jane = nil	//没有执行deinit
```

> 循环引用容易出现内存泄露

#### weak

```swift
class Person {
	var firstName: String
	var lastName: String
	
	init(firstName: String, lastName: String) {
		self.firstName = firstName
		self.lastName = lastName
	}
}

class Student: Person {
	weak var partner: Student?
	deinit {
		print("\(firstName) being deallocated!")
	}
}

var john: Student? = Student(firstName: "Johnny", lastName: "Appleseed")
var jane: Student? = Student(firstName: "Jane", lastName: "Appleseed")
john?.partner = jane
jane?.partner = john

john = nil		//Johnny being deallocated!
jane = nil		//Jane being deallocated!
```



## 第16章：枚举

### 第一个枚举

```swift
let months = ["January", "February", "March", "April", "May",
			  "June", "July", "August", "September", "October",
			  "November", "December"]

func semester(for month: String) -> String {
	switch month {
	case "August", "September", "October", "November", "December":
		return "Autumn"
	case "January", "February", "March", "April", "May":
		return "Spring"
	default:
		return "Not in the school year"
	}
}

print(semester(for: "April"))	//Spring
```

```swift
enum Month {
	case january
	case february
	case march
	case april
	case may
	case june
	case july
	case august
	case september
	case october
	case november
	case december
}

func semester(for month: Month) -> String {
	switch month {
	case Month.august, Month.september, Month.october, Month.november, Month.december:
		return "Autumn"
	case Month.january, Month.february, Month.march, Month.april, Month.may:
		return "Spring"
	default:
		return "Not in the school year"
	}
}

print(semester(for: Month.april))	//april
```

```swift
enum Month {
	case january, february, march, april, may, june, july, august, september, october, november, december
}

func semester(for month: Month) -> String {
	switch month {
	case .august, .september, .october, .november, .december:
		return "Autumn"
	case .january, .february, .march, .april, .may:
		return "Spring"
	default:
		return "Not in the school year"
	}
}

print(semester(for: .april))	//april
```

> 如果case均为枚举的值，一般可以不用default

```swift
enum Month {
	case january, february, march, april, may, june, july, august, september, october, november, december
}

func semester(for month: Month) -> String {
	switch month {
	case .august, .september, .october, .november, .december:
		return "Autumn"
	case .january, .february, .march, .april, .may:
		return "Spring"
	case .june, .july:
		return "Summer"
	}
}

print(semester(for: .april))
```

### Raw值

#### Raw使用

> raw值的类型，可以是String，Float，Character等

```swift
enum Month: Int {
	case january = 1, february = 2, march = 3, april = 4, may = 5, june = 6, july = 7, august = 8, september = 9, october = 10, november = 11, december = 12
}

func semester(for month: Month) -> String {
	switch month {
	case .august, .september, .october, .november, .december:
		return "Autumn"
	case .january, .february, .march, .april, .may:
		return "Spring"
	case .june, .july:
		return "Summer"
	}
}

print(semester(for: .april))	//Spring
```

```swift
enum Month: Int {
	case january = 1, february, march, april, may, june, july, august, september, october, november, december
}

func semester(for month: Month) -> String {
	switch month {
	case .august, .september, .october, .november, .december:
		return "Autumn"
	case .january, .february, .march, .april, .may:
		return "Spring"
	case .june, .july:
		return "Summer"
	}
}

print(semester(for: .april))		//Spring
```

#### 访问raw值

```swift
enum Month: Int {
	case january = 1, february, march, april, may, june, july, august, september, october, november, december
}

func monthsUntilWinterBreak(from month: Month) -> Int {
	return Month.december.rawValue - month.rawValue
}
print(monthsUntilWinterBreak(from: .april))
```

#### String raw值

```swift
import Foundation

enum Icon: String {
	case music
	case sports
	case weather
	
	var filename: String {
		return "\(rawValue.capitalized).png"
	}
}

let icon = Icon.weather
print(icon.filename)	//Weather.png
```

#### 无序的raw值

```swift
import Foundation

enum Coin: Int {
	case penny = 1
	case nickel = 5
	case dime = 10
	case quarter = 25
}

let coin = Coin.quarter
print(coin.rawValue)		//25
```

### 关联值

> 枚举不能同时拥有raw值和关联值

```swift
var balance = 100

func withdraw(amount: Int) -> WithdrawalResult {
	if amount <= balance {
		balance -= amount
		return .success(newBalance: balance)
	} else {
		return .error(message: "Not enough money!")
	}
}

enum WithdrawalResult {
	case success(newBalance: Int)
	case error(message: String)
}

let result = withdraw(amount: 99)

switch result {
	case .success(let newBalance):
		print("Your new balance is: \(newBalance)")
	case .error(let message):
		print(message)
}		//Your new balance is: 1
```

>1. 使用let去读取关联值，关联值可以自由访问
>2. newBalance和message只是switch中的常量

```swift
enum HTTPMethod {
	case get
	case post(body: String)
}

let request = HTTPMethod.post(body: "Hi there")

guard case .post(let body) = request else {
	fatalError("No message was posted")
}
print(body)
```

### 枚举作为状态使用

```swift
enum TrafficLight {
	case red, yellow, green
}

let trafficLight = TrafficLight.red
print(trafficLight)		//red
```

### Case-less枚举

```swift
enum Math {
	static func factorial(of number: Int) -> Int {
		return (1...number).reduce(1, *)
	}
}

let factorial = Math.factorial(of: 6)
print(factorial)		//720
```

### Optionals

```swift
var age: Int?
age = 17
age = nil

switch age {
	case .none:
		print("No value")
	case .some(let value):
		print("Got a value: \(value)")
}	//No value
```

## 第17章：协议

### 协议介绍

> 1. 协议可以定义为一个接口或模板，像struct，class或enum
> 2. 定义的协作，无需在协议内实现
> 3. 协议可以适用于class，struct，enum
> 4. 当一个类型实现了协议的所有成员，则可以说它遵循了协议
> 5. 协议中的方法，不允许定义默认参数

#### 协议语法

```swift
protocol Vehicle {
	func accelerate()
	func stop()
}

class Unicycle: Vehicle {
	var peddling = false
	
	func accelerate() {
		peddling = true
	}
	
	func stop() {
		peddling = false
	}
}
```

#### 协议中的方法

```swift
enum Direction {
	case left
	case right
}

protocol Vehicle {
	func accelerate()
	func stop()
	func turn(direction: Direction)
	func description() -> String
}

class Unicycle: Vehicle {
	var peddling = false
	
	func accelerate() {
		peddling = true
	}
	
	func stop() {
		peddling = false
	}
}
```

#### 协议中的属性

```swift
protocol VehicleProperties {
	var weight: Int { get }
	var name: String { get set }
}
```

#### 协议初始化

```swift
protocol Account {
	var value: Double { get set }
	init(initialAmount: Double)
	init?(transferAccount: Account)
}

class BitcoinAccount: Account {
	var value: Double
	required init(initialAmount: Double) {
		value = initialAmount
	}
	required init?(transferAccount: Account) {
		guard transferAccount.value > 0.0 else {
			return nil
		}
		value = transferAccount.value
	}
}

var accountType: Account.Type = BitcoinAccount.self
let account = accountType.init(initialAmount: 30.00)
let transferAccount = accountType.init(transferAccount: account)!

print(account.value)			//30.00
print(transferAccount.value)	//30.00
```

#### 协议继承

```swift
protocol Vehicle {
	func accelerate()
	func stop()
}

protocol WheeledVehicle: Vehicle {
	var numberOfWheels: Int { get }
	var wheelSize: Double { get set }
}
```

> 如需遵循WheeledVehicle协议，则需要实现WheeledVehicle和Vehicle所有的属性

### 协议实现

```swift
protocol Vehicle {
	func accelerate()
	func stop()
}

class Bike: Vehicle {
	var peddling = false
	var brakesApplied = false
	
	func accelerate() {
		peddling = true
		brakesApplied = false
	}
	
	func stop() {
		peddling = false
		brakesApplied = true
	}
}

let bike = Bike()
bike.accelerate()
print(bike.peddling)			//true
print(bike.brakesApplied)		//false

bike.stop()
print(bike.peddling)			//false
print(bike.brakesApplied)		//true
```

#### 属性实现

```swift
protocol Vehicle {
	func accelerate()
	func stop()
}

protocol WheeledVehicle: Vehicle {
	var numberOfWheels: Int { get }
	var wheelSize: Double { get set }
}

class Bike: WheeledVehicle {
	
	let numberOfWheels = 2
	var wheelSize = 16.0
	var peddling = false
	var brakesApplied = false
	
	func accelerate() {
		peddling = true
		brakesApplied = false
	}
	
	func stop() {
		peddling = false
		brakesApplied = true
	}
}

let bike = Bike()
print(bike.numberOfWheels)		//2
print(bike.wheelSize)			//16.0
bike.wheelSize = 20.0
print(bike.wheelSize)			//20.0
```

#### 协议中的关联类型

```swift
protocol WeightCalculatable {
	associatedtype WeightType
	func calculateWeight() -> WeightType
}

class HeavyThing: WeightCalculatable {
	typealias WeightType = Int
	
	func calculateWeight() -> Int {
		return 100
	}
}

class LightThing: WeightCalculatable {
	typealias WeightType = Double
	
	func calculateWeight() -> Double {
		return 0.0025
	}
}

let weightedThing: WeightCalculatable = LightThing()
print(weightedThing)
```

> 使用typealias显性的明确关联类型，但非必需

#### 多协议实现

```swift
protocol Vehicle {
	func accelerate()
	func stop()
}

protocol Wheeled {
	var numberOfWheels: Int { get }
	var wheelSize: Double { get set }
}

class Bike: Vehicle, Wheeled {
	//
}
```

#### 扩展和协议遵循

```swift
protocol Reflective {
	var typeName: String { get }
}

extension String: Reflective {
	var typeName: String {
		return "I'm a String"
	}
}

let title = "Swift Apprentice!"
print(title.typeName)		//I'm a String
```

```swift
protocol Vehicle {
	func accelerate()
	func stop()
}

protocol Wheeled {
	var numberOfWheels: Int { get }
	var wheelSize: Double { get set }
}

class AnotherBike {
	var peddling = false
	var wheelSize = 16.0
}

extension AnotherBike: Wheeled {
	var numberOfWheels: Int {
		return 2
	}
}

extension AnotherBike: Vehicle {
	func accelerate() {
		peddling = true
	}
	
	func stop() {
		peddling = false
	}
}

var b1 = AnotherBike()
print(b1.numberOfWheels)	//2
b1.accelerate()
print(b1.peddling)			//true
```

#### 引用类型使用

> 协议可以适用于值类型和引用类型

```swift
protocol Named {
	var name: String { get set }
}

class ClassyName: Named {
	var name: String
	init(name: String) {
		self.name = name
	}
}

struct StructyName: Named {
	var name: String
}

var named: Named = ClassyName(name: "Classy")
var copy = named

named.name = "Still Classy"
print(named.name)		//Still Classy
print(copy.name)		//Still Classy

named = StructyName(name: "Structy")
copy = named

named.name = "Still Structy?"
print(named.name)		//Still Structy?
print(copy.name)		//Structy
```

#### 限制协议使用

```swift
protocol Named: class {
	var name: String { get set }
}

class ClassyName: Named {
	var name: String
	init(name: String) {
		self.name = name
	}
}

var named: Named = ClassyName(name: "Classy")
var copy = named

named.name = "Still Classy"
print(named.name)			//Still Classy
print(copy.name)			//Still Classy
```

### 协议在标准库中的使用 

```swift
struct Record {
	var wins: Int
	var losses: Int
}

protocol Equatable {
	static func ==(lhs: Self, rhs: Self) -> Bool
}

extension Record: Equatable {
	static func ==(lhs: Record, rhs: Record) -> Bool {
		return lhs.wins == rhs.wins && lhs.losses == rhs.losses
	}
}
let recordA = Record(wins: 10, losses: 5)
let recordB = Record(wins: 10, losses: 5)

print(recordA == recordB)		//true
```



## 第18章：通用

# 第四部分：高级内容

## 第19章：访问控制和代码组织

## 第20章：自定义操作和下标

## 第21章：模式匹配

## 第22章：错误处理

## 第23章：异步闭包和内存管理

## 第24章：值类型和值语法

## 第25章：面向协议编程