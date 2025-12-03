def minutes_to_human(total_minutes: int) -> str:
    hours = total_minutes // 60
    minutes = total_minutes % 60
    return f"{hours} hrs {minutes} minutes"

if __name__ == "__main__":
    mins = int(input("Enter minutes: "))
    print(minutes_to_human(mins))