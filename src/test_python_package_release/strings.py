"""String manipulation helpers."""


def reverse_string(s: str) -> str:
    """Reverse a string.

    Args:
        s: The string to reverse.

    Returns:
        The characters of ``s`` in reverse order.

    Examples:
        >>> reverse_string("hello")
        'olleh'
    """
    return s[::-1]


def snake_to_camel(s: str) -> str:
    """Convert a snake_case string to camelCase.

    Args:
        s: A string in snake_case.

    Returns:
        The string in camelCase.

    Examples:
        >>> snake_to_camel("hello_world")
        'helloWorld'
    """
    parts = s.split("_")
    return parts[0] + "".join(p.title() for p in parts[1:])


def count_words(s: str) -> int:
    """Count the words in a string.

    Args:
        s: The text to inspect. Words are separated by whitespace.

    Returns:
        The number of words, or 0 for an empty or whitespace-only string.

    Examples:
        >>> count_words("  hello   world ")
        2
        >>> count_words("   ")
        0
    """
    return len(s.split()) if s.strip() else 0


def camel_to_snake(s: str) -> str:
    """Convert a camelCase string to snake_case.

    Args:
        s: A string in camelCase.

    Returns:
        The string in snake_case.

    Examples:
        >>> camel_to_snake("helloWorld")
        'hello_world'
    """
    result = []
    for i, ch in enumerate(s):
        if ch.isupper() and i > 0:
            result.append("_")
        result.append(ch.lower())
    return "".join(result)


def truncate(s: str, max_length: int, suffix: str = "...") -> str:
    """Truncate a string to a maximum length.

    Args:
        s: The string to truncate.
        max_length: Maximum length of the result, including the suffix.
        suffix: Text appended when truncation occurs.

    Returns:
        ``s`` unchanged if it fits, otherwise a shortened string ending with ``suffix``.

    Examples:
        >>> truncate("Hello, world!", 8)
        'Hello...'
        >>> truncate("short", 10)
        'short'
    """
    if len(s) <= max_length:
        return s
    return s[: max_length - len(suffix)] + suffix
