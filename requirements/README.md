# Requirements library for card acquiring

256 requirements in 16 modules, from merchant onboarding to regulatory reporting. Use them as a checklist for the scope discussion and as first drafts. Each entry has a priority, a source, parameters and a way to prove that it is met.

| Process | Files |
|---|---|
| acquiring-requirements-library | [.csv](acquiring-requirements-library.csv) · [.xlsx](acquiring-requirements-library.xlsx) |
| acquiring-requirements-library-jira | [.csv](acquiring-requirements-library-jira.csv) |
| acquiring-requirements-library-sample-chapter | [.docx](acquiring-requirements-library-sample-chapter.docx) |

192 entries rest on a public rule, cited by section. The rule is the reason; the wording and the design are the author's, and another design may satisfy the rule as well. The other 64 are good practice. 149 entries name matching cases in the [test case library](../test-cases/).

## How to start

1. Open the workbook and filter *Module* to the parts that your project changes.
2. Filter *Priority* to Must and look at the entries with a public rule first. Talk to compliance before you drop one of them.
3. Give every parameter a value and write down who decided it. Values marked illustrative are samples.
4. Import the Jira file into a test project first, and check the field mapping there.

The [page of the library](https://elikalinn.com/resources/acquiring-requirements-library/) has a filter that exports your selection, and three worked selections. How to write a good requirement: [Requirements for card projects](https://elikalinn.com/guides/requirements-for-card-projects/).
