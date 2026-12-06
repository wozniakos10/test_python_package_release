"""Basic arithmetic operations."""


def add(a: float, b: float) -> float:
    """Add two numbers.

    Args:
        a: First addend.
        b: Second addend.

    Returns:
        The sum of ``a`` and ``b``.

    Examples:
        >>> add(2, 3)
        5
        >>> add(0.5, 0.25)
        0.75
    """
    return a + b


def subtract(a: float, b: float) -> float:
    """Subtract one number from another.

    Args:
        a: Minuend.
        b: Subtrahend.

    Returns:
        The difference ``a - b``.

    Examples:
        >>> subtract(5, 3)
        2
        >>> subtract(0.5, 1)
        -0.5
    """
    return a - b


def multiply(a: float, b: float) -> float:
    """Multiply two numbers.

    Args:
        a: First factor.
        b: Second factor.

    Returns:
        The product of ``a`` and ``b``.

    Examples:
        >>> multiply(4, 3)
        12
        >>> multiply(2.5, 2)
        5.0
    """
    return a * b


def divide(a: float, b: float) -> float:
    """Divide one number by another.

    Args:
        a: Dividend.
        b: Divisor.

    Returns:
        The quotient of ``a`` and ``b``.

    Raises:
        ZeroDivisionError: If ``b`` is zero.

    Examples:
        >>> divide(6, 3)
        2.0
        >>> divide(1, 0)
        Traceback (most recent call last):
            ...
        ZeroDivisionError: Cannot divide by zero
    """
    if b == 0:
        raise ZeroDivisionError("Cannot divide by zero")
    return a / b


def power(base: float, exponent: float) -> float:
    """Raise a number to a power.

    Args:
        base: The base value.
        exponent: The exponent.

    Returns:
        ``base`` raised to the power of ``exponent``.

    Examples:
        >>> power(2, 3)
        8
        >>> power(2, -1)
        0.5
    """
    return base**exponent


def modulo(a: float, b: float) -> float:
    """Compute the remainder of a division.

    Args:
        a: Dividend.
        b: Divisor.

    Returns:
        The remainder of ``a`` divided by ``b``.

    Raises:
        ZeroDivisionError: If ``b`` is zero.

    Examples:
        >>> modulo(7, 3)
        1
        >>> modulo(1, 0)
        Traceback (most recent call last):
            ...
        ZeroDivisionError: Cannot modulo by zero
    """
    if b == 0:
        raise ZeroDivisionError("Cannot modulo by zero")
    return a % b


def sqrt(x: float) -> float:
    """Compute the square root of a number.

    Args:
        x: A non-negative number.

    Returns:
        The square root of ``x``.

    Raises:
        ValueError: If ``x`` is negative.

    Examples:
        >>> sqrt(9)
        3.0
        >>> sqrt(-1)
        Traceback (most recent call last):
            ...
        ValueError: Cannot take square root of a negative number
    """
    if x < 0:
        raise ValueError("Cannot take square root of a negative number")
    return x**0.5


def is_divisible(a: float, b: float) -> bool:
    """Check whether one number is evenly divisible by another.

    Args:
        a: Dividend.
        b: Divisor.

    Returns:
        True if ``a`` is divisible by ``b`` with no remainder, otherwise False.

    Raises:
        ZeroDivisionError: If ``b`` is zero.

    Examples:
        >>> is_divisible(10, 5)
        True
        >>> is_divisible(10, 3)
        False
    """
    if b == 0:
        raise ZeroDivisionError("Cannot divide by zero")
    return a % b == 0
