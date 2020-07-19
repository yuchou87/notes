# Cypress学习笔记

## 1. 快速入门

### 1.1 安装

```shell
npm install cypress --save-dev
npm install -g mirror-config-china
yarn add cypress --dev
```

### 1.2 运行

```shell
# 打开ide
./node_modules/.bin/cypress open
$(npm bin)/cypress open

yarn run cypress open

# 控制台运行
./node_modules/.bin/cypress run
./node_modules/.bin/cypress run -b chrome --headless
cypress run --record --key a84f5ab4-a03b-44e6-9497-e36b2695d50e
```

### 1.3 示例(example.spec.js)

```shell
describe('My First Test', function () {
  it('Gets, types and asserts', function () {
    cy.visit('https://example.cypress.io')

    cy.contains('type').click()

    // 应该存在一个包含'/commands/actions'的新URL
    cy.url().should('include', '/commands/actions')

    // 获取一个输入, 输入进去并且验证文本值已经更新了
    cy.get('.action-email')
      .type('fake@email.com')
      .should('have.value', 'fake@email.com')
  })
})
```

### 1.4 设置(cypress.json)

```shell
{
  "baseUrl": "https://example.cypress.io",
  "env": {
    "foo": "bar",
    "some": "value"
  },
  "reporter": "junit",
  "reporterOptions": {
    "mochaFile": "cypress/results/my-test-output-[hash].xml",
    "toConsole": true
  }
}

```

## 2. 报告设置

### 2.1 安装库

```shell
npm install --save-dev mocha mocha-multi-reporters mocha-junit-reporter
npm install --save-dev mocha mochawesome mochawesome-merge mochawesome-report-generator
```

### 2.2 配置(cypress.json)

```shell
{
  "baseUrl": "https://example.cypress.io",
  "env": {
    "foo": "bar",
    "some": "value"
  },
  "reporter": "mochawesome",
  "reporterOptions": {
    "reportDir": "cypress/results",
    "overwrite": false,
    "html": false,
    "json": true
  }
}
```

### 2.3 配置(package.json)

```shell
{
  "scripts": {
    "delete:reports": "rm cypress/results/* || true",
    "prereport": "npm run delete:reports",
    "report": "cypress run -b chrome --headless"
  }
}
```

### 2.4 运行

```shell
# 运行
npm run report

# 
npx mochawesome-merge --reportDir cypress/results > mochawesome.json
```

## 3. 容器使用

> 

## 4. 并发运行

> [Running Cypress Tests in Parallel](https://testdriven.io/blog/running-cypress-tests-in-parallel/)

## 5. 自定义运行

> https://github.com/cypress-io/cypress-example-recipes/tree/master/examples/fundamentals__module-api

## 6. 参考资料

> https://github.com/testdrivenio/cypress-parallel
>
> https://testdriven.io/blog/testing-angular-with-cypress-and-docker/
>
> https://testdriven.io/blog/modern-frontend-testing-with-cypress/
>
> https://github.com/cypress-io/cypress-example-kitchensink
>
> https://github.com/cypress-io/cypress-example-recipes
>
> https://github.com/cypress-io/cypress-realworld-app
>
> https://github.com/YOU54F/cypress-slack-reporter

