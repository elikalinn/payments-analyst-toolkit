# Practice questions for the CCBA® and CBAP® exams

815 multiple-choice questions on business analysis, each with four options, one best answer, an explanation and a link to the chapter that covers it. They follow the BABOK® Guide, version 3.

The questions are original and come from the author's study book. They are not from the International Institute of Business Analysis (IIBA®), and a score with them does not predict your exam result.

I do not hold a CBAP or CCBA. The study companion and practice questions on elikalinn.com are study material, not proof of a certificate.

| File | What it is |
|---|---|
| [`exam-questions.csv`](exam-questions.csv) | One row per question; UTF-8, comma. In Excel open it with *Data > From Text/CSV* |
| [`exam-questions.json`](exam-questions.json) | The same questions, and the texts of the case studies |
| [`case-studies.md`](case-studies.md) | The texts of 9 case studies. 45 questions refer to them and cannot be answered without the text |

## How many, and on what

| Knowledge area | CCBA level | CBAP level |
|---|---|---|
| Business Analysis Planning and Monitoring | 58 | 51 |
| Elicitation and Collaboration | 83 | 48 |
| Requirements Life Cycle Management | 76 | 44 |
| Strategy Analysis | 62 | 49 |
| Requirements Analysis and Design Definition | 122 | 87 |
| Solution Evaluation | 48 | 51 |
| Key concepts and competencies | 27 | 9 |

The last row covers key concepts and underlying competencies. The exams do not list them as an area of their own.

## Columns

| Column | Meaning |
|---|---|
| `id` | Number of the question in the book: Q14.1 is the first question of chapter 14. It stays the same between versions |
| `knowledge_area`, `task`, `task_name` | Place in the BABOK Guide |
| `level` | CCBA or CBAP |
| `case_study` | Title of the case study, if the question needs one |
| `question`, `option_a` to `option_d`, `answer` | The question; `answer` is a letter from A to D. In the JSON file the options are one object |
| `explanation` | Why the answer is right, and for many questions why the others are not |
| `trap` | How the most tempting wrong option was built: [six traps in scenario questions](https://elikalinn.com/resources/scenario-question-traps/) |
| `book_sections` | Sections of the book that cover the question |
| `chapter`, `chapter_url` | The chapter of the first of these sections, to read online |

Explanations name the BABOK task by its number, such as 7.3, and the chapter to read. Three kinds of shorthand turn up in them:

- **The Tap Program** is the book's running case, a fictional acquiring bank that rebuilds card acceptance. M1 to M24 are its months, O1 to O8 its objectives, E1 to E9 its incidents.
- **D, G and C** in CBAP explanations are levels of the IIBA competency grid: demonstrates, guides practice, creates rules.
- **Input, guideline, element** are the parts of a task in the BABOK Guide.

## Ways to use them

- **By area.** Filter `knowledge_area` and `level` in the CSV file and hide the columns from `answer` onwards.
- **By kind of mistake.** Write down your answers, then count the wrong ones by `trap`.
- **In your own program.** Ten questions at random, in Python:

```python
import json, random

data = json.load(open("exam-questions.json", encoding="utf-8"))
pool = [q for q in data["questions"] if q["knowledge_area"] == "Strategy Analysis" and not q["case_study"]]
for q in random.sample(pool, 10):
    print(q["id"], q["question"])
    for letter, text in q["options"].items():
        print("  ", letter, text)
```

The [exam trainer](https://elikalinn.com/resources/cbap-ccba-exam-trainer/) uses the same questions in the browser, with timed mock exams and a list of your mistakes. The [book](https://elikalinn.com/books/babok-ccba-cbap/) is free to read online.

## Terms

© Eli Kalinn, 2026. Free to read and share with attribution, not for resale.

These are the terms of the book the questions come from. They differ from the licence of the other folders: CC BY 4.0 does not apply here.

CBAP®, CCBA® and BABOK® are registered trademarks of the International Institute of Business Analysis (IIBA®). This folder is an independent study aid, not affiliated with or endorsed by IIBA.
