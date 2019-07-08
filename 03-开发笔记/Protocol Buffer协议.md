# Protocol Buffer协议介绍

```json
$ cat addressbook.proto 
syntax = "proto2";

package tutorial;

message Person {
    required string name = 1;
    required int32 id = 2;
    optional string email = 3;

    enum PhoneType {
        MOBILE = 0;
        HOME = 1;
        WORK = 2;
    }

    message PhoneNumber {
        required string number = 1;
        optional PhoneType type = 2 [default = HOME];
    }

    repeated PhoneNumber phones = 4;
}

message AddressBook {
      repeated Person people = 1;
}
```

# Protocol Buffer使用示例

## 安装

```shell
$ unzip protoc-3.4.0-osx-x86_64.zip
```

## 编译

```shell
$ protoc --python_out=. addressbook.proto	# 默认生成"文件名_pb2.py"的文件
```

## 使用

```python
>>> import addressbook_pb2
>>> person = addressbook_pb2.Person()
>>> person.id = 1234
>>> person.name = "John Doe"
>>> person.email = "xfufo@qq.com"
>>> phone = person.phones.add()
>>> dir(person.phones)
['MergeFrom', '__class__', '__delattr__', '__delitem__', '__doc__', '__eq__', '__format__', '__ge__', '__getattribute__', '__getitem__', '__gt__', '__hash__', '__init__', '__le__', '__len__', '__lt__', '__ne__', '__new__', '__reduce__', '__reduce_ex__', '__repr__', '__setattr__', '__setitem__', '__sizeof__', '__str__', '__subclasshook__', 'add', 'extend', 'pop', 'remove', 'sort']
>>> phone.number = "555-4321"
>>> phone.type = addressbook_pb2.Person.HOME
>>> person
name: "John Doe"
id: 1234
email: "xfufo@qq.com"
phones {
  number: "555-4321"
  type: HOME
}

>>> 
```

## 写消息

```python
#! /usr/bin/python

import addressbook_pb2
import sys

# This function fills in a Person message based on user input.


def PromptForAddress(person):
    person.id = int(raw_input("Enter person ID number: "))
    person.name = raw_input("Enter name: ")

    email = raw_input("Enter email address (blank for none): ")
    if email != "":
        person.email = email

    while True:
        number = raw_input("Enter a phone number (or leave blank to finish): ")
        if number == "":
            break

        phone_number = person.phones.add()
        phone_number.number = number

        type = raw_input("Is this a mobile, home, or work phone? ")
        if type == "mobile":
            phone_number.type = addressbook_pb2.Person.MOBILE
        elif type == "home":
            phone_number.type = addressbook_pb2.Person.HOME
        elif type == "work":
            phone_number.type = addressbook_pb2.Person.WORK
        else:
            print "Unknown phone type; leaving as default value."

# Main procedure:  Reads the entire address book from a file,
#   adds one person based on user input, then writes it back out to the same
#   file.
if len(sys.argv) != 2:
    print "Usage:", sys.argv[0], "ADDRESS_BOOK_FILE"
    sys.exit(-1)

address_book = addressbook_pb2.AddressBook()

# Read the existing address book.
try:
    f = open(sys.argv[1], "rb")
    address_book.ParseFromString(f.read())
    f.close()
except IOError:
    print sys.argv[1] + ": Could not open file.  Creating a new one."

# Add an address.
PromptForAddress(address_book.people.add())

# Write the new address book back to disk.
f = open(sys.argv[1], "wb")
f.write(address_book.SerializeToString())
f.close()
```

## 写消息测试

```shell
$ python write_msg.py address_book
address_book: Could not open file.  Creating a new one.
Enter person ID number: 12
Enter name: yuchou
Enter email address (blank for none): 
Enter a phone number (or leave blank to finish): 11111-111
Is this a mobile, home, or work phone? mobile
Enter a phone number (or leave blank to finish): 
$ ls
address_book		addressbook_pb2.py	ddd			write_msg.py
addressbook.proto	addressbook_pb2.pyc	read_msg.py
$ cat address_book

 
yuchou 
      "
	11111-111
```

## 读消息

```python
#! /usr/bin/python

import addressbook_pb2
import sys

# Iterates though all people in the AddressBook and prints info about them.


def ListPeople(address_book):
    for person in address_book.people:
        print "Person ID:", person.id
        print "  Name:", person.name
        if person.HasField('email'):
            print "  E-mail address:", person.email

        for phone_number in person.phones:
            if phone_number.type == addressbook_pb2.Person.MOBILE:
                print "  Mobile phone #: ",
            elif phone_number.type == addressbook_pb2.Person.HOME:
                print "  Home phone #: ",
            elif phone_number.type == addressbook_pb2.Person.WORK:
                print "  Work phone #: ",
            print phone_number.number

# Main procedure:  Reads the entire address book from a file and prints all
#   the information inside.
if len(sys.argv) != 2:
    print "Usage:", sys.argv[0], "ADDRESS_BOOK_FILE"
    sys.exit(-1)

address_book = addressbook_pb2.AddressBook()

# Read the existing address book.
f = open(sys.argv[1], "rb")
address_book.ParseFromString(f.read())
f.close()

ListPeople(address_book)
```

## 读消息测试

```shell
$ python read_msg.py address_book
Person ID: 12
  Name: yuchou
  Mobile phone #:  11111-111
```

# 参考资料

> https://developers.google.com/protocol-buffers/docs/pythontutorial
>
> https://github.com/eishay/jvm-serializers/wiki
>
> https://www.ibm.com/developerworks/cn/linux/l-cn-gpb/