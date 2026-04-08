def format_time(m):
    if m <= 0:
        return "0 minutes"
    h = m // 60
    r = m % 60
    if h:
        return f"{h} hr{'s' if h>1 else ''} {r} minutes"
    return f"{r} minutes"

print(format_time(130))
print(format_time(110))
print(format_time(0))
