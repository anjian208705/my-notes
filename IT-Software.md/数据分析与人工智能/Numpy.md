# Numpy

# np.newaxis

一般用于添加维度，比如如下的一位数组的形状是 (3,)

```python
arr = np.array([1,2,3])
```

利用`np.newaxis`添加维度后形状变为 (3, 1)

```python
arr[:, np.newaxis]
```

- ​`:`表示选定所有元素

‍
