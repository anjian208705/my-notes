# Kotlin

# Random随机数生成

## 4位随机数字生成

```kotlin
val rand = Random()
val intCode = rand.ints(1, 1000, 10000).findFirst().asInt
```

这个code就是1000到10000中的随机数，也就是随机4位字符

# 日期处理

日期一般使用`DateTimeFormatter`进行格式化处理，`DateTimeFormatter`的声明方式如下（这里是yyyy-MM-dd格式）：

```kotlin
val fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd")
```

使用方式如下：

```kotlin
// 将LocalDateTime转换为yyyy-MM-dd格式
fmt.format(LocalDateTime.of(2024,12,12,0,0))
// 输出：2024-12-12

// 转化字符串为LocalDate类型
val date = LocalDate.parse("2024-01-01", fmt)
```

# 利用反射进行动态实例化

```kotlin
    private var content = mapOf(
        1 to ::SingleFragment,
        2 to ::MultFragment,
        3 to ::BlankFragment,
        4 to ::AnswerFragment
    )

// 使用方式
                        val target = content[1]!!
                        return target.invoke(param)
```

# String.format格式化

## 转换为时间格式mm:ss

```kotlin
String.format("%02d:%02d", 1, 1)
// 01:01
```

- ​`%02d`：补零两位数字

‍
