# Session2

做完用时4小时（规定3个半小时）。115%的规定时间

# 问题

1. 忘记kotlin时间格式的转换了（yyyy-MM-dd字符串转换为LocalDate对象）

    ```kotlin
    val fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd")
    LocalDate.from(fmt.parse("2020-01-01"))
    ```
2. kotlin前补零记不太清，稍微想了一下

    ```kotlin
    "%02d".format(1)
    // result: 01
    ```
3. RecyclerView列表项的左右滑动事件触发逻辑忘记了

    > list: 列表数据源
    >
    > 下面notifyItemRangeChanged更新数据时包括了后面一行的数据是防止出现渲染异常
    >

    ```kotlin
    val callback = object : ItemTouchHelper.SimpleCallback(0, ItemTouchHelper.LEFT or ItemTouchHelper.RIGHT) {
        override fun onMove(
            recyclerView: RecyclerView,
            viewHolder: RecyclerView.ViewHolder,
            target: RecyclerView.ViewHolder
        ): Boolean {
            return true
        }
        override fun onSwiped(viewHolder: RecyclerView.ViewHolder, direction: Int) {
            val item = list.getJSONObject(viewHolder.adapterPosition)
            when (direction) {
                ItemTouchHelper.LEFT -> removeItem(item)
                ItemTouchHelper.RIGHT -> loadItem(item)
            }
            var to = viewHolder.adapterPosition+1
            if (to > list.length()-1) to = list.length()-1
            adapter.notifyItemRangeChanged(viewHolder.adapterPosition, to)
        }
    }
    ItemTouchHelper(callback).attachToRecyclerView(rvList)
    ```

# 收获

1. 判断日期是否为双休日

    ```kotlin
    var inWeekend = date.DayOfWeek is (int)DayOfWeek.Sunday or (int)DayOfWeek.Saturday;
    ```
2. .NET Framework4.8的WebAPI不需要配置就可以直接作为文件图床的，发布之后也不需要做什么配置

# 接下来的任务

1. 研究安卓的全局异常捕获

‍
