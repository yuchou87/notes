# Vue-Golang CRUD 项目过程

## 1. Vue 项目过程

### 1.1 安装及项目配置

#### 1.1.1 安装

```shell
# 安装vue cli
$ yarn global add @vue/cli
# 创建client项目
$ vue create client
```

#### 1.1.2 项目结构及说明

##### 1.1.2.1 项目结构

```shell
$ vue create client
? Please pick a preset: Manually select features
? Check the features needed for your project: Babel, Router, Linter
? Use history mode for router? (Requires proper server setup for index fallback in production) Yes
? Pick a linter / formatter config: Airbnb
? Pick additional lint features: (Press <space> to select, <a> to toggle all, <i> to invert selection)Lint on save
? Where do you prefer placing config for Babel, PostCSS, ESLint, etc.? In package.json
? Save this as a preset for future projects? No
 
$ tree -I "node_modules"
.
├── client
│   ├── babel.config.js
│   ├── package.json
│   ├── public
│   │   ├── favicon.ico
│   │   └── index.html
│   ├── README.md
│   ├── src
│   │   ├── App.vue
│   │   ├── assets
│   │   │   └── logo.png
│   │   ├── components
│   │   │   └── HelloWorld.vue
│   │   ├── main.js
│   │   ├── router
│   │   │   └── index.js
│   │   └── views
│   │       ├── About.vue
│   │       └── Home.vue
│   └── yarn.lock
└── README.md

7 directories, 14 files
```

##### 1.1.2.2 目录及文件说明

| 名称         | 说明                               |
| ------------ | ---------------------------------- |
| main.js      | app入口点，vue加载及初始化的根组件 |
| App.vue      | 根组件，第一个被渲染的组件         |
| "components" | UI组件存放位置                     |
| router.js    | 组件url定义及映射文件              |
| "views"      | UI组件                             |
| "assets"     | 静态文件目录                       |

> 组件由三部分组成，template、script和style
>
> 1. template：组件的特定html
> 2. script：组件逻辑实现
> 3. style：css样式

#### 1.1.3 运行调试

```shell
$ cd client
$ yarn serve
```

### 1.2 添加Ping组件

#### 1.2.1 创建Ping.vue

> 进入`client/src/components`目录，创建`Ping.vue`

```js
<template>
  <div>
    <p>{{ msg }}</p>
  </div>
</template>

<script>
export default {
  name: "Ping",
  data() {
    return {
      msg: "Hello!"
    };
  }
};
</script>

<style>
</style>
```

#### 1.2.2 更新router.js

> 进入`client/src/router.js`，添加`/ping` 到 `Ping` 组件的映射关系

```shell
import Vue from 'vue';
import VueRouter from 'vue-router';
import Ping from '../components/Ping.vue';

Vue.use(VueRouter);

const routes = [{
  path: '/ping',
  name: 'Ping',
  component: Ping,
}];

const router = new VueRouter({
  mode: 'history',
  base: process.env.BASE_URL,
  routes,
});

export default router;
```

#### 1.2.3 移除默认导航

> 进入`client/src/App.vue` ，移除默认的导航

```js
<template>
  <div id="app">
    <router-view />
  </div>
</template>

<style>
#app {
  font-family: "Avenir", Helvetica, Arial, sans-serif;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
  text-align: center;
  color: #2c3e50;
}

#nav {
  padding: 30px;
}

#nav a {
  font-weight: bold;
  color: #2c3e50;
}

#nav a.router-link-exact-active {
  color: #42b983;
}
</style>

```

#### 1.2.4 访问Ping页面

```shell
$ curl http://localhost:8080/ping
```

#### 1.2.5 使用axios库重构Ping.vue

##### 1.2.5.1安装

```shell
yarn add axios
```

##### 1.2.5.2 Ping.vue

```shell
<template>
  <div>
    <p>{{ msg }}</p>
  </div>
</template>

<script>
import axios from "axios";
export default {
  name: "Ping",
  data() {
    return {
      msg: ""
    };
  },
  methods: {
    getMessage() {
      const path = "http://localhost:8080/ping";
      axios
        .get(path)
        .then(res => {
          this.msg = res.data;
        })
        .catch(error => {
          console.error(error);
        });
    }
  },
  created() {
    this.getMessage();
  }
};
</script>

<style></style>

```

> 1. methods： 组件的内部方法
> 2. created：组件生命周期

##### 1.2.5.3 创建Ping组件的Mock数据

> 进入`public` 目录，创建`api`目录，创建`ping` 文件

```html
Pong!
```

### 1.3 添加Bootstrap

#### 1.3.1 安装

```shell
$ yarn add bootstrap
```

#### 1.3.2 添加Bootstrap样式到main.js

>进入`client/src/main.js`

```js
import 'bootstrap/dist/css/bootstrap.css'
import Vue from 'vue';
import App from './App.vue';
import router from './router';

Vue.config.productionTip = false;

new Vue({
  router,
  render: h => h(App),
}).$mount('#app');
```

#### 1.3.3 更新App.vue的样式

> 进入`client/src/App.vue`，添加`style`样式

```css
<style>
#app {
  margin-top: 60px
}
</style>
```

#### 1.3.4 更新Ping.vue组件

```shell
<template>
  <div class="container">
    <button type="button" class="btn btn-primary">{{ msg }}</button>
  </div>
</template>
```

### 1.4 添加Books组件

#### 1.4.1 创建Books.vue

>进入`client/src/components`目录，创建`Books.vue`

```js
<template>
<div class="container">
  <p>books</p>
</div>
</template>

<script>
export default {
  name: 'Books',
};
</script>

<style scoped>

</style>
```

#### 1.4.2 更新router.js

> 进入`client/src/router.js`，添加`/books` 到 `Books` 组件的映射关系

```js
import Vue from 'vue';
import VueRouter from 'vue-router';
// eslint-disable-next-line import/extensions
import Ping from '../components/Ping';
// eslint-disable-next-line import/extensions
import Books from '../components/Books';

Vue.use(VueRouter);

const routes = [
  {
    path: '/ping',
    name: 'ping',
    component: Ping,
  }, {
    path: '/',
    name: 'books',
    component: Books,
  },
];

const router = new VueRouter({
  mode: 'history',
  base: process.env.BASE_URL,
  routes,
});

export default router;

```

#### 1.4.3 添加样式

```js
<template>
<div class="container">
  <div class="row">
    <div class="col-sm-10">
      <h1>Books</h1>
      <hr><br><br>
      <button type="button" class="btn btn-success btn-sm">Add Book</button>
      <br><br>
      <table class="table table-hover">
        <thead>
        <tr>
          <th scope="col">Title</th>
          <th scope="col">Author</th>
          <th scope="col">Read?</th>
          <th></th>
        </tr>
        </thead>
        <tbody>
        <tr>
          <td>foo</td>
          <td>bar</td>
          <td>foobar</td>
          <td>
            <div class="btn-group" role="group">
              <button type="button" class="btn btn-warning btn-sm">Update</button>
              <button type="button" class="btn btn-danger btn-sm">Delete</button>
            </div>
          </td>
        </tr>
        </tbody>
      </table>
    </div>
  </div>
</div>
</template>

<script>
export default {
  name: 'Books',
};
</script>

<style scoped>

</style>

```

#### 1.4.4 添加books组件的逻辑

```js
<template>
<div class="container">
  <div class="row">
    <div class="col-sm-10">
      <h1>Books</h1>
      <hr><br><br>
      <button type="button" class="btn btn-success btn-sm">Add Book</button>
      <br><br>
      <table class="table table-hover">
        <thead>
        <tr>
          <th scope="col">Title</th>
          <th scope="col">Author</th>
          <th scope="col">Read?</th>
          <th></th>
        </tr>
        </thead>
        <tbody>
        <tr v-for="(book, index) in books" :key="index">
          <td>{{book.title}}</td>
          <td>{{book.author}}</td>
          <td>
            <span v-if="book.read">Yes</span>
            <span v-else>No</span>
          </td>
          <td>
            <div class="btn-group" role="group">
              <button type="button" class="btn btn-warning btn-sm">Update</button>
              <button type="button" class="btn btn-danger btn-sm">Delete</button>
            </div>
          </td>
        </tr>
        </tbody>
      </table>
    </div>
  </div>
</div>
</template>

<script>
import axios from 'axios';

export default {
  name: 'Books',
  data() {
    return {
      books: [],
    };
  },
  methods: {
    getBooks() {
      const path = 'http://localhost:8080/api/books';
      axios.get(path)
        .then((res) => {
          this.books = res.data.books;
        })
        .catch((error) => {
          console.error(error);
        });
    },
  },
  created() {
    this.getBooks();
  },
};
</script>

<style scoped>

</style>

```

#### 1.4.5 创建Books接口的Mock数据

> `public/api/books`

```json
{
    "status": "success",
    "books": [
        {
            "title": "On the Road",
            "author": "Jack Kerouac",
            "read": true
        },
        {
            "title": "Harry Potter and the Philosopher's Stone",
            "author": "J. K. Rowling",
            "read": false
        },
        {
            "title": "Green Eggs and Ham",
            "author": "Dr. Seuss",
            "read": true
        }
    ]
}
```

### 1.5 Bookstrap Vue

#### 1.5.1 安装

```shell
$ yarn add bootstrap-vue
```

#### 1.5.2 使用

> 进入`client/src/main.js`，导入bootstrap-vue

```js
import 'bootstrap/dist/css/bootstrap.css';
import BootstrapVue from 'bootstrap-vue';
import Vue from 'vue';
import App from './App.vue';
import router from './router';

Vue.use(BootstrapVue);
Vue.config.productionTip = false;

new Vue({
  router,
  render: h => h(App),
}).$mount('#app');

```

### 1.6 Books模型设计

```js
<template>
<div class="container">
  <div class="row">
    <div class="col-sm-10">
      <h1>Books</h1>
      <hr><br><br>
      <button type="button" class="btn btn-success btn-sm" v-b-modal.book-modal>Add Book</button>
      <br><br>
      <table class="table table-hover">
        <thead>
        <tr>
          <th scope="col">Title</th>
          <th scope="col">Author</th>
          <th scope="col">Read?</th>
          <th></th>
        </tr>
        </thead>
        <tbody>
        <tr v-for="(book, index) in books" :key="index">
          <td>{{book.title}}</td>
          <td>{{book.author}}</td>
          <td>
            <span v-if="book.status">Yes</span>
            <span v-else>No</span>
          </td>
          <td>
            <div class="btn-group" role="group">
              <button type="button" class="btn btn-warning btn-sm">Update</button>
              <button type="button" class="btn btn-danger btn-sm">Delete</button>
            </div>
          </td>
        </tr>
        </tbody>
      </table>
    </div>
  </div>
  <b-modal ref="addBookModal" id="book-modal" title="Add a new book" hide-footer>
  <b-form @submit="onSubmit" @reset="onReset" class="w-100">
    <b-form-group id="form-title-group" label="Title" label-for="form-title-input">
      <b-form-input id="form-title-input"
                    type="text"
                    v-model="addBookForm.title"
                    required
                    placeholder="Enter title">
      </b-form-input>
    </b-form-group>
    <b-form-group id="form-author-group" label="Author:" label-for="form-author-input">
      <b-form-input id="form-author-input"
                    type="text"
                    v-model="addBookForm.author"
                    required
                    placeholder="Enter author">
      </b-form-input>
    </b-form-group>
    <b-form-group id="form-read-group">
      <b-form-checkbox-group v-model="addBookForm.status" id="form-checks">
        <b-form-checkbox value="true">Read?</b-form-checkbox>
      </b-form-checkbox-group>
    </b-form-group>
    <b-button type="submit" variant="primary">Submit</b-button>
    <b-button type="reset" variant="danger">Reset</b-button>
  </b-form>
  </b-modal>
</div>
</template>

<script>
import axios from 'axios';

export default {
  name: 'Books',
  data() {
    return {
      books: [],
      addBookForm: {
        title: '',
        author: '',
        status: [],
      },
    };
  },
  methods: {
    getBooks() {
      const path = 'http://localhost:5000/books';
      axios.get(path)
        .then((res) => {
          this.books = res.data.data;
        })
        .catch((error) => {
          // eslint-disable-next-line no-console
          console.error(error);
        });
    },
    addBook(payload) {
      const path = 'http://localhost:5000/book';
      axios.post(path, payload)
        .then(() => {
          this.getBooks();
        })
        .catch((error) => {
          // eslint-disable-next-line no-console
          console.log(error);
          this.getBooks();
        });
    },
    initForm() {
      this.addBookForm.title = '';
      this.addBookForm.author = '';
      this.addBookForm.status = [];
    },
    onSubmit(evt) {
      evt.preventDefault();
      this.$refs.addBookModal.hide();
      let status = false;
      if (this.addBookForm.status[0]) status = true;
      const payload = {
        title: this.addBookForm.title,
        author: this.addBookForm.author,
        status,
      };
      this.addBook(payload);
      this.initForm();
    },
    onReset(evt) {
      evt.preventDefault();
      this.$refs.addBookModal.hide();
      this.initForm();
    },
  },
  created() {
    this.getBooks();
  },
};
</script>

<style scoped>

</style>
```

> 1. `addBookForm`，通过`v-model`方式，绑定`form`的`input`，以实现双向绑定
> 2. `onSubmit`，用户成功提交表单时触发。提交后，将会阻止正常的浏览器行为`evt.preeventDefault()`，关闭表单时，触发`this.$refs.addBookModal.hide()`，然后触发`addBook` 方法，最后清空表单`initForm()`
> 3. `addBook`，发送POST请求添加新书

### 1.7 Alert组件

#### 1.7.1 Alert.vue组件编写

> 进入`client/src/components`，创建`Alert.vue`组件 

```js
<template>
  <div>
    <b-alert variant="success" show>{{ message }}</b-alert>
  </div>
</template>

<script>
export default {
  props: ['message'],
};
</script>

<style>

</style>
```

#### 1.7.2 导入Book.vue组件

```js
<template>
<div class="container">
  <div class="row">
    <div class="col-sm-10">
      <h1>Books</h1>
      <hr><br><br>
      <alert :message="message" v-if="showMessage"></alert>
      <button type="button" class="btn btn-success btn-sm" v-b-modal.book-modal>Add Book</button>
      <br><br>
      <table class="table table-hover">
        <thead>
        <tr>
          <th scope="col">Title</th>
          <th scope="col">Author</th>
          <th scope="col">Read?</th>
          <th></th>
        </tr>
        </thead>
        <tbody>
        <tr v-for="(book, index) in books" :key="index">
          <td>{{book.title}}</td>
          <td>{{book.author}}</td>
          <td>
            <span v-if="book.status">Yes</span>
            <span v-else>No</span>
          </td>
          <td>
            <div class="btn-group" role="group">
              <button type="button" class="btn btn-warning btn-sm">Update</button>
              <button type="button" class="btn btn-danger btn-sm">Delete</button>
            </div>
          </td>
        </tr>
        </tbody>
      </table>
    </div>
  </div>
  <b-modal ref="addBookModal" id="book-modal" title="Add a new book" hide-footer>
  <b-form @submit="onSubmit" @reset="onReset" class="w-100">
    <b-form-group id="form-title-group" label="Title" label-for="form-title-input">
      <b-form-input id="form-title-input"
                    type="text"
                    v-model="addBookForm.title"
                    required
                    placeholder="Enter title">
      </b-form-input>
    </b-form-group>
    <b-form-group id="form-author-group" label="Author:" label-for="form-author-input">
      <b-form-input id="form-author-input"
                    type="text"
                    v-model="addBookForm.author"
                    required
                    placeholder="Enter author">
      </b-form-input>
    </b-form-group>
    <b-form-group id="form-read-group">
      <b-form-checkbox-group v-model="addBookForm.status" id="form-checks">
        <b-form-checkbox value="true">Read?</b-form-checkbox>
      </b-form-checkbox-group>
    </b-form-group>
    <b-button type="submit" variant="primary">Submit</b-button>
    <b-button type="reset" variant="danger">Reset</b-button>
  </b-form>
  </b-modal>
</div>
</template>

<script>
import axios from 'axios';
import Alert from './Alert.vue';

export default {
  name: 'Books',
  data() {
    return {
      books: [],
      addBookForm: {
        title: '',
        author: '',
        status: [],
      },
      message: '',
      showMessage: false,
    };
  },
  components: {
    alert: Alert,
  },
  methods: {
    getBooks() {
      const path = 'http://localhost:5000/books';
      axios.get(path)
        .then((res) => {
          this.books = res.data.data;
        })
        .catch((error) => {
          // eslint-disable-next-line no-console
          console.error(error);
        });
    },
    addBook(payload) {
      const path = 'http://localhost:5000/book';
      axios.post(path, payload)
        .then(() => {
          this.getBooks();
          this.message = 'Book added!';
          this.showMessage = true;
        })
        .catch((error) => {
          // eslint-disable-next-line no-console
          console.log(error);
          this.getBooks();
        });
    },
    initForm() {
      this.addBookForm.title = '';
      this.addBookForm.author = '';
      this.addBookForm.status = [];
    },
    onSubmit(evt) {
      evt.preventDefault();
      this.$refs.addBookModal.hide();
      let status = false;
      if (this.addBookForm.status[0]) status = true;
      const payload = {
        title: this.addBookForm.title,
        author: this.addBookForm.author,
        status,
      };
      this.addBook(payload);
      this.initForm();
    },
    onReset(evt) {
      evt.preventDefault();
      this.$refs.addBookModal.hide();
      this.initForm();
    },
  },
  created() {
    this.getBooks();
  },
};
</script>

<style scoped>

</style>
```

> 1. 默认`showMessage`为`false`

### 1.8 Books更新和删除操作

#### 1.8.1 添加新modal到form

```js
<template>
<div class="container">
  <div class="row">
    <div class="col-sm-10">
      <h1>Books</h1>
      <hr><br><br>
      <alert :message="message" v-if="showMessage"></alert>
      <button type="button" class="btn btn-success btn-sm" v-b-modal.book-modal>Add Book</button>
      <br><br>
      <table class="table table-hover">
        <thead>
        <tr>
          <th scope="col">Title</th>
          <th scope="col">Author</th>
          <th scope="col">Read?</th>
          <th></th>
        </tr>
        </thead>
        <tbody>
        <tr v-for="(book, index) in books" :key="index">
          <td>{{book.title}}</td>
          <td>{{book.author}}</td>
          <td>
            <span v-if="book.status">Yes</span>
            <span v-else>No</span>
          </td>
          <td>
            <div class="btn-group" role="group">
              <button
                type="button"
                class="btn btn-warning btn-sm"
                v-b-modal.book-update-modal
                @click="editBook(book)"
                >
                Update
              </button>
              <button
                type="button"
                class="btn btn-danger btn-sm"
                @click="onDeleteBook(book)"
                >
                Delete
                </button>
            </div>
          </td>
        </tr>
        </tbody>
      </table>
    </div>
  </div>
  <b-modal ref="addBookModal" id="book-modal" title="Add a new book" hide-footer>
  <b-form @submit="onSubmit" @reset="onReset" class="w-100">
    <b-form-group id="form-title-group" label="Title" label-for="form-title-input">
      <b-form-input id="form-title-input"
                    type="text"
                    v-model="addBookForm.title"
                    required
                    placeholder="Enter title">
      </b-form-input>
    </b-form-group>
    <b-form-group id="form-author-group" label="Author:" label-for="form-author-input">
      <b-form-input id="form-author-input"
                    type="text"
                    v-model="addBookForm.author"
                    required
                    placeholder="Enter author">
      </b-form-input>
    </b-form-group>
    <b-form-group id="form-read-group">
      <b-form-checkbox-group v-model="addBookForm.status" id="form-checks">
        <b-form-checkbox value="true">Read?</b-form-checkbox>
      </b-form-checkbox-group>
    </b-form-group>
    <b-button type="submit" variant="primary">Submit</b-button>
    <b-button type="reset" variant="danger">Reset</b-button>
  </b-form>
  </b-modal>

  <b-modal ref="editBookModal"
          id="book-update-modal"
          title="Update"
          hide-footer>
    <b-form @submit="onSubmitUpdate" @reset="onResetUpdate" class="w-100">
    <b-form-group id="form-title-edit-group"
                  label="Title:"
                  label-for="form-title-edit-input">
        <b-form-input id="form-title-edit-input"
                      type="text"
                      v-model="editForm.title"
                      required
                      placeholder="Enter title">
        </b-form-input>
      </b-form-group>
      <b-form-group id="form-author-edit-group"
                    label="Author:"
                    label-for="form-author-edit-input">
          <b-form-input id="form-author-edit-input"
                        type="text"
                        v-model="editForm.author"
                        required
                        placeholder="Enter author">
          </b-form-input>
        </b-form-group>
      <b-form-group id="form-read-edit-group">
        <b-form-checkbox-group v-model="editForm.status" id="form-checks">
          <b-form-checkbox value="true">Read?</b-form-checkbox>
        </b-form-checkbox-group>
      </b-form-group>
      <b-button-group>
        <b-button type="submit" variant="primary">Update</b-button>
        <b-button type="reset" variant="danger">Cancel</b-button>
      </b-button-group>
    </b-form>
  </b-modal>
</div>
</template>

<script>
import axios from 'axios';
import Alert from './Alert.vue';

export default {
  name: 'Books',
  data() {
    return {
      books: [],
      addBookForm: {
        title: '',
        author: '',
        status: [],
      },
      editForm: {
        id: '',
        title: '',
        author: '',
        status: [],
      },
      message: '',
      showMessage: false,
    };
  },
  components: {
    alert: Alert,
  },
  methods: {
    getBooks() {
      const path = 'http://localhost:5000/books';
      axios.get(path)
        .then((res) => {
          this.books = res.data.data;
        })
        .catch((error) => {
          // eslint-disable-next-line no-console
          console.log(error);
        });
    },
    addBook(payload) {
      const path = 'http://localhost:5000/book';
      axios.post(path, payload)
        .then(() => {
          this.getBooks();
          this.message = 'Book added!';
          this.showMessage = true;
        })
        .catch((error) => {
          // eslint-disable-next-line no-console
          console.log(error);
          this.getBooks();
        });
    },
    updateBook(payload, bookID) {
      const path = `http://localhost:5000/book/${bookID}`;
      axios.put(path, payload)
        .then(() => {
          this.getBooks();
          this.message = 'Book updated!';
          this.showMessage = true;
        })
        .catch((error) => {
          // eslint-disable-next-line no-console
          console.log(error);
          this.getBooks();
        });
    },
    removeBook(bookID) {
      const path = `http://localhost:5000/book/${bookID}`;
      axios.delete(path)
        .then(() => {
          this.getBooks();
          this.message = 'Book removed!';
          this.showMessage = true;
        })
        .catch((error) => {
          // eslint-disable-next-line no-console
          console.log(error);
          this.getBooks();
        });
    },
    initForm() {
      this.addBookForm.title = '';
      this.addBookForm.author = '';
      this.addBookForm.status = [];
      this.editForm.id = '';
      this.editForm.title = '';
      this.editForm.author = '';
      this.editForm.status = [];
    },
    onSubmit(evt) {
      evt.preventDefault();
      this.$refs.addBookModal.hide();
      let status = false;
      if (this.addBookForm.status[0]) status = true;
      const payload = {
        title: this.addBookForm.title,
        author: this.addBookForm.author,
        status,
      };
      this.addBook(payload);
      this.initForm();
    },
    onReset(evt) {
      evt.preventDefault();
      this.$refs.addBookModal.hide();
      this.initForm();
    },
    editBook(book) {
      this.editForm = book;
    },
    onSubmitUpdate(evt) {
      evt.preventDefault();
      this.$refs.editBookModal.hide();
      let status = false;
      if (this.editForm.status[0]) status = true;
      const payload = {
        title: this.editForm.title,
        author: this.editForm.author,
        status,
      };
      this.updateBook(payload, this.editForm.id);
    },
    onResetUpdate(evt) {
      evt.preventDefault();
      this.$refs.editBookModal.hide();
      this.initForm();
      this.getBooks();
    },
    onDeleteBook(book) {
      this.removeBook(book.id);
    },
  },
  created() {
    this.getBooks();
  },
};
</script>

<style scoped>

</style>
```

## 2. Golang 项目过程

### 2.1 安装及项目配置

#### 2.1.1 安装

```shell
$ mkdir server
$ go mod init github.com/yuchou87/vue-golang-crud
$ go get -u github.com/gorilla/mux
$ go get -u github.com/gorilla/handlers
$ go get -u github.com/lib/pq
```

#### 2.1.2 目录结构

```shell
$ tree

```

### 2.2 基础文件

#### 2.2.1 main.go

```go
package main

import (
	"github.com/yuchou87/vue-golang-crud/server/app"
	"github.com/yuchou87/vue-golang-crud/server/comm"
)

func main() {
	dbUser := comm.GetEnv("DB_USER", "postgres")
	dbPass := comm.GetEnv("DB_PASS", "test123456")
	dbName := comm.GetEnv("DB_NAME", "postgres")
	dbHost := comm.GetEnv("DB_HOST", "10.0.0.5")
	a := app.App{}
	a.Initialize(dbUser, dbPass, dbName, dbHost)
	a.Run(":5000")
}
```

#### 2.2.2 app.go

```go
package app

import (
	"database/sql"
	"encoding/json"
	"fmt"
	"log"
	"net/http"

	"github.com/gorilla/handlers"
	"github.com/gorilla/mux"
	_ "github.com/lib/pq"
)

type App struct {
	Router *mux.Router
	DB     *sql.DB
}

// Initialize With Router
func (a *App) Initialize(user, password, dbname, host string) {
	connectionString := fmt.Sprintf("user=%s password=%s dbname=%s host=%s", user, password, dbname, host)

	var err error
	a.DB, err = sql.Open("postgres", connectionString)
	if err != nil {
		log.Fatal(err)
	}

	router := mux.NewRouter()
	router.Handle("/ping", pingHandler()).Methods("GET")
	a.Router = router
}

// Run with CORS
func (a *App) Run(addr string) {
	corsOptions := handlers.CORSOption(handlers.AllowedOrigins([]string{"*"}))
	log.Fatal(http.ListenAndServe(addr, handlers.CORS(corsOptions)(a.Router)))
}

func respondWithError(w http.ResponseWriter, code int, message string) {
	respondWithJSON(w, code, map[string]string{"error": message})
}

func respondWithJSON(w http.ResponseWriter, code int, payload interface{}) {
	response, _ := json.Marshal(payload)

	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(code)
	w.Write(response)
}
```

#### 2.2.3 handlers.go

```go
package app

import "net/http"

func pingHandler() http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Write([]byte("Pong!"))
	})
}
```

#### 2.2.4 books.go

```go
package model

import (
	"database/sql"
	"errors"
)

type Book struct {
	ID     int    `json:"id"`
	Title  string `json:"title"`
	Author string `json:"author"`
	Read   bool   `json:"read"`
}

func (b *Book) getBook(db *sql.DB) error {
	return errors.New("Not implemented")
}

func (b *Book) updateBook(db *sql.DB) error {
	return errors.New("Not implemented")
}

func (b *Book) deleteBook(db *sql.DB) error {
	return errors.New("Not implemented")
}

func (b *Book) createBook(db *sql.DB) error {
	return errors.New("Not implemented")
}

func getBooks(db *sql.DB, start, count int) ([]Book, error) {
	return nil, errors.New("Not implemented")
}
```

#### 2.2.5 env.go

```go
package comm

import "os"

// GetEnv checks whether an environment variable is set, returning a fallback value
// if the environment variable is not set
func GetEnv(key, fallback string) string {
	if value, ok := os.LookupEnv(key); ok {
		return value
	}
	return fallback
}

```

#### 2.2.6 测试及运行

```shell
$ go run main.go
$ curl http://localhost:5000/ping
```







### 2.5 接口测试

```shell
$ curl -X GET \
  http://localhost:5000/books

$ curl -X POST \
  http://localhost:5000/book \
  -H 'Content-Type: application/json' \
  -d '{
    "title": "test",
    "author": "yuchou",
    "status": false
}'

$ curl -X GET \
  http://localhost:5000/book/2

$ curl -X DELETE \
  http://localhost:5000/book/2
  
$ curl -X PUT \
  http://localhost:5000/book/1 \
  -d '{
    "title": "test",
    "author": "yuchou",
    "status": true
}'
```

