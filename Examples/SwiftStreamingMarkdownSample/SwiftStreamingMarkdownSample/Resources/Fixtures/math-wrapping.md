# Inline math wrapping

Medium-length inline formula: by the binomial theorem \( (a + b)^n = \sum_{k=0}^{n} \binom{n}{k} a^{n-k} b^k = a^n + n a^{n-1} b + \cdots + b^n \), a result already introduced in elementary algebra.

长行内公式的换行由顶层关系符与二元运算符提供断点：\(S_n = \sum_{k=1}^{n} k^2 = \frac{n(n+1)(2n+1)}{6} = \frac{1}{3}n^3 + \frac{1}{2}n^2 + \frac{1}{6}n = \Theta(n^3)\)，运算符留在行尾，不会孤立在行首。

连乘与求和混排时，\(\cdot\) 也是断点：\(\zeta(s) = \sum_{n=1}^{\infty} \frac{1}{n^s} = \prod_{p} \frac{1}{1 - p^{-s}}\)，其中 \(p\) 遍历所有素数。对于没有顶层断点的单个分式 \( \frac{n(n+1)(2n+1)}{6} \)，它作为一个不可拆分的附件整体移动，不做缩放。

Short inline formulas such as \(a^2 + b^2 = c^2\), \(e^{i\pi} + 1 = 0\), and \(F = ma\) stay on one line without extra spacing.
