def unique(s):
    result = ""
    for ch in s:
        if ch not in result:
            result += ch
    return result

print(unique("programming"))
print(unique(""))
