# typescript 学习笔记

## 1. 开发环境安装

```shell
npm install -g typescript
npm install -g ts-node

# 生成package.json
npm init -y
# 生成tsconfig.json
tsc --init
npm i webpack webpack-cli webpack-dev-server -D
npm i ts-loader typescript -D
npm i html-webpack-plugin -D
npm i clean-webpack-plugin -D
npm i webpack-merge -D
```

## 2. 语法基础

### 2.1 Basic Types

```typescript
// Boolean
let isDone: boolean = false
console.log(isDone)

// Number
let decimal: number = 6
let hex: number = 0xf00d
let binary: number = 0b1010
let octal: number = 0o774
console.log(octal)

// String
let color: string = 'blue'
color = 'red'
console.log(color)

let fullName: string = `Bob Bobbington`
let age: number = 37
let sentence: string = `Hello, my name is ${fullName}.

I'll be ${age + 1} years old next month.`
console.log(sentence)

// Array
let list: number[] = [1, 2, 3]
let list1: Array<string> = ['1', '2', '3']
console.log(list1)

// Tuple
let x: [string, number]
x = ['hello', 10]
console.log(x[0])

// Enum
enum Color {
  Red,
  Green,
  Blue,
}

let c: Color = Color.Green
console.log(c)

enum Color1 {
  Red = 1,
  Green = 2,
  Blue = 4,
}

let c1: Color1 = Color1.Green
console.log(c1)

enum Color2 {
  Red = 1,
  Green,
  Blue,
}

let c2: Color2 = Color2.Green
console.log(c2)

// Any
let notSure: any = 4
notSure = 'maybe a string insted'
notSure = false
console.log(notSure)

let list2: any[] = [1, true, 'free']
list2[1] = 100
console.log(list2[1])

// Void
function warnUser(): void {
  console.log('This is my warning message')
}

warnUser()
```

### 2.2 Variable Declarations

```typescript
var a = 10

function f() {
  var message = 'Hello, world!'
  return message
}

console.log(f())

function f1() {
  var a = 10
  return function g() {
    var b = a + 1
    return b
  }
}

var g = f1()
console.log(g())

function f2() {
  var a = 1

  a = 2
  var b = g()
  a = 3
  return b
  function g() {
    return a
  }
}

console.log(f2())

// let

let hello = 'Hello'

// const
const numLivesForCar = 9

// Destructuring
let input = [1, 2]
let [first, second] = input
console.log(first)
console.log(second)

let [first1, ...rest] = [1, 2, 3, 4]
console.log(first1)
console.log(rest)

let tuple: [number, string, boolean] = [7, 'hello', true]
let [a1, b1, c1] = tuple

type C = { a2: string; b?: number }
function f3({ a2, b }: C): void {}
```

### 2.3 interface

```typescript
// basic interface
interface Person {
  firstName: string
  lastName: string
}

function greeter(person: Person) {
  return 'Hello, ' + person.firstName + ' ' + person.lastName
}

let user = { firstName: 'yu', lastName: 'chou' }

console.log(greeter(user))

// interface extends
enum Gender {
  male,
  female,
}

interface Study extends Person {
  age: number
  sex?: Gender
}

function Hello(study: Study) {
  console.log(study.firstName + study.lastName + ' ' + study.age + ' ' + study.sex)
}

// let s = { firstName: 'yu', lastName: 'chou', age: 18, sex: Gender.female }

let s = {} as Study
s.age = 20
s.firstName = 'yu'
s.lastName = 'chou'
s.sex = Gender.female

Hello(s)

// interface implements
interface Cat {
  run(): void
}

class MiniCat implements Cat {
  run() {
    console.log('run run')
  }
}

const cat = new MiniCat()
console.log(cat.run())
```

### 2.4 class

> 1. `public` 默认自动创建该属性，允许在类内外被调用
> 2. `private` 允许在类内被使用
> 3. `protected` 允许在类内及继承的子类中使用

```typescript
// basic class
class Student {
  fullName: string
  constructor(public firstName: string, public middleInitial: string, public lastName: string) {
    this.fullName = firstName + ' ' + middleInitial + ' ' + lastName
  }

  greeter() {
    return 'Hello, ' + this.fullName
  }
}

const study = new Student('yu', '&', 'chou')
console.log(study.greeter())

// class extends
class MidStudy extends Student {
  hello() {
    return 'Hi hi...'
  }
}

const ms = new MidStudy('yu', '&', 'chou')
console.log(ms.hello())
```

### 2.5 functions

```typescript
// Named function
function add(x: number, y: number) {
  return x + y
}

// Anonymous function
let myAdd = function (x: number, y: number) {
  return x + y
}

// Arrow function
const hello = () => {}
```

### 2.6 generics

```typescript
function identity<T>(arg: T): T {
  return arg
}

let output1 = identity<string>('myString')
console.log(output1)

let output2 = identity('myString')
console.log(output2)

function join<T>(first: T, second: T) {
  return `${first}${second}`
}

console.log(join<string | number>(2, 'hi'))
```

## 3. React

```shell
npx create-react-app my-app --template typescript --use-yarn
```
