# question 1

# Convert minutes into human readable form


def convert_minutes(m):
    hours = m // 60
    minutes = m % 60

    if hours == 0:
        return f"{minutes} minutes"
    elif minutes == 0:
        return f"{hours} hrs"
    else:
        return f"{hours} hrs {minutes} minutes"

print(convert_minutes(130)) 
print(convert_minutes(110)) 



# question 2 

# Remove duplicates from a string using a loop


def remove_duplicates(s):
    seen = ""
    for char in s:
        if char not in seen:
            seen += char
    return seen

print(remove_duplicates("mississippi"))  # misp


