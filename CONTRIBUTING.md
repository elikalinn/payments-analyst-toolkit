# Contributing

Corrections and small additions are welcome. The files are built from the materials of [elikalinn.com](https://elikalinn.com/), so an accepted change goes into the source first and appears here with the next release. That also means a pull request may be closed and its content still be used; the changelog then credits you, if you want that.

## What helps most

- **A factual error**, with a link to a public source: a scheme rule book, a regulator's page, a standard.
- **A file that does not open** or does not import, with the name and version of the program.
- **A test case that is missing**, described as one narrow question with the expected result at each party.
- **A second way to solve** an SQL task or a lab, if it teaches something the first does not.

## What cannot be accepted

- Anything marked confidential, restricted or internal, or available only to participants of a scheme. This includes Jaywan and UAESWITCH specifications, vendor manuals and test scripts of schemes.
- Real transaction data, real card numbers, keys, passwords, names or contact details. A masked extract from a production system is still production data.
- Text or pictures copied from somewhere else.

If you see any of this in the repository, please open an issue that names the file, without repeating the content.

## How to propose a change

1. For anything larger than a typo, open an issue first.
2. Change as little as possible. Office files cannot be compared line by line, so for `.xlsx` and `.docx` say in the issue which sheet and cell, or which section, should change.
3. Run the check that also runs on every pull request. It needs Python 3.10 or later and nothing else:

   ```
   python tools/validate.py
   ```

By contributing you agree that your contribution is published under the licences of this repository: CC BY 4.0 for content, MIT for code.
