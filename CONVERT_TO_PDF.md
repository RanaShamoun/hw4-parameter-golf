# How to Convert Report to PDF & Submit

## Option 1: Using Markdown to PDF Converter (Easiest)

### Online Tools (No Installation)
1. **Pandoc Online:** https://pandoc.org/try/
   - Paste your markdown
   - Select "PDF" as output format
   - Download the PDF

2. **CloudConvert:** https://cloudconvert.com/md-to-pdf
   - Upload your markdown file
   - Converts to PDF automatically

3. **Markdown to PDF Editor:** https://markdowntopdf.com/
   - Paste markdown
   - Click "Generate PDF"
   - Download

### In VS Code (Local)
1. Install extension: "Markdown PDF" by yzane
2. Right-click your `.md` file → "Markdown PDF: Export (pdf)"
3. PDF saved in same folder

### Command Line (Linux/Mac)

**Install Pandoc (if needed):**
```bash
# Ubuntu/Debian
sudo apt-get install pandoc

# macOS
brew install pandoc
```

**Convert to PDF:**
```bash
# Basic conversion
pandoc HW4_REPORT_FINAL.md -o HW4_REPORT_FINAL.pdf

# With better formatting
pandoc HW4_REPORT_FINAL.md \
  --from markdown \
  --to pdf \
  --pdf-engine=xelatex \
  -o HW4_REPORT_FINAL.pdf

# With table of contents
pandoc HW4_REPORT_FINAL.md \
  --toc \
  --number-sections \
  -o HW4_REPORT_FINAL.pdf
```

---

## Option 2: Google Docs (Easy Formatting)

1. Go to https://docs.google.com/document/create
2. Paste your markdown into new doc
3. Format headings manually (Heading 1, 2, etc.)
4. Format tables (Insert → Table)
5. File → Download → PDF Document

---

## Option 3: GitHub (Automatic PDF)

1. Push your markdown to GitHub
2. GitHub automatically renders it nicely
3. Print to PDF (Ctrl+P → Save as PDF)
4. GitHub's rendering is clean and academic

---

## Final Report Formatting Checklist

Before converting to PDF, verify:

```
STRUCTURE
  [ ] Title page with your name, date, course
  [ ] Table of contents (or just section headers)
  [ ] Page numbers on every page
  [ ] Consistent font (e.g., Times New Roman 12pt, or Arial 11pt)
  
CONTENT
  [ ] All [BRACKETED] placeholders replaced
  [ ] All numbers match your actual results
  [ ] All tables have captions
  [ ] All figures have captions and references
  
FORMATTING
  [ ] Headings: Consistent hierarchy (H1 for sections, H2 for subsections)
  [ ] Paragraphs: Proper spacing between paragraphs
  [ ] Tables: Readable, with borders
  [ ] Code blocks: Monospace font, indented
  [ ] Lists: Properly formatted with bullets or numbers
  
ACADEMIC STYLE
  [ ] Past tense for methods and results
  [ ] Present tense for discussion and conclusions
  [ ] No contractions (use "cannot" not "can't")
  [ ] No first-person singular (use "we" or passive voice)
  [ ] Consistent terminology throughout
  
LENGTH
  [ ] 6-8 pages (not counting appendices)
  [ ] No single word-wrapped sentence exceeds one line
  [ ] Figures/tables don't take up more than 2 pages
```

---

## Markdown Tips for Clean PDF Output

### For Professional-Looking Tables
Use markdown tables with consistent formatting:
```markdown
| Column 1 | Column 2 | Column 3 |
|----------|----------|----------|
| Data 1   | Data 2   | Data 3   |
| Data 4   | Data 5   | Data 6   |

Table 1: Caption describing this table
```

### For Code and Commands
Use triple backticks with language specifier:
```markdown
```python
# This is Python code
def train_model(config):
    return model
```
```

### For Emphasis
- *Italics* for emphasis
- **Bold** for strong emphasis
- Never use ALL CAPS

### For Equations
If you need math notation in Markdown:
```markdown
The efficiency is calculated as:
Efficiency = Actual_Improvement / Additive_Expectation
```

For LaTeX equations (if supported):
```markdown
Efficiency = $\frac{\text{Actual}}{\text{Expected}}$
```

---

## GitHub Rendering (Best for Academic Work)

If you push to GitHub and render the PDF from there:

1. **GitHub Preview (Best):**
   - Push markdown to your repository
   - Open on GitHub web interface
   - Right-click → Print → Save as PDF
   - Gets your GitHub README styling

2. **GitHub Pages (Professional):**
   - Create GitHub Pages site
   - Use Jekyll theme for styling
   - Automatic beautiful rendering
   - Convert to PDF from browser

---

## Submission Guidelines

**What to submit:**
- [ ] PDF version of your report (HW4_REPORT_FINAL.pdf)
- [ ] Configuration files referenced in report
- [ ] Leaderboard row (can be in report or separate)
- [ ] Git history showing all results pushed

**Where to submit:**
- Check your course portal for submission link
- Usually: Canvas, Gradescope, or GitHub
- File naming: `HW4_REPORT_[YourName].pdf`

**Before submitting:**
1. Download and open the PDF to verify rendering
2. Check that all numbers are readable
3. Verify table formatting isn't broken
4. Confirm page count is 6-8 pages
5. Ensure font size is readable (12pt or larger)

---

## Expected File Sizes

```
Document → PDF conversion size estimates:
- 6-page markdown report → 400-800 KB PDF (single-spaced)
- With tables and results → 500-1000 KB PDF
- With embedded images → 1-2 MB PDF
```

---

## If You Have Formatting Issues

**Problem: Tables are misaligned**
- Solution: Use simpler table format, or submit markdown + PDF

**Problem: Fonts are ugly**
- Solution: Use Pandoc with `--variable=fontfamily:TeX Gyre Termes`

**Problem: Page breaks are weird**
- Solution: Add `\newpage` before appendices (works in Pandoc)

**Problem: Images aren't showing**
- Solution: Use absolute file paths or embed as base64

---

## Quick Command to Convert & View

**Linux/Mac:**
```bash
# Convert markdown to PDF
pandoc HW4_REPORT_FINAL.md -o HW4_REPORT_FINAL.pdf

# View the PDF
open HW4_REPORT_FINAL.pdf  # macOS
xdg-open HW4_REPORT_FINAL.pdf  # Linux

# Or verify it was created
ls -lh HW4_REPORT_FINAL.pdf
```

**Windows (PowerShell):**
```powershell
# Convert markdown to PDF (requires Pandoc installed)
pandoc HW4_REPORT_FINAL.md -o HW4_REPORT_FINAL.pdf

# View PDF
Invoke-Item HW4_REPORT_FINAL.pdf
```

---

## Recommended Workflow

```
1. Write your report in HW4_REPORT_TEMPLATE.md
   ↓
2. Save as HW4_REPORT_FINAL.md
   ↓
3. Proof-read in VS Code or text editor
   ↓
4. Convert to PDF using one of the methods above
   ↓
5. Open PDF and verify formatting
   ↓
6. If formatting issues, fix markdown and reconvert
   ↓
7. Download final PDF
   ↓
8. Submit to course portal with git commit history
```

---

## Final Submission Checklist

```
Before hitting submit:

Report Quality
  [ ] Title page has your name and date
  [ ] All sections follow the template structure
  [ ] All numbers are correct (compare with results/)
  [ ] No placeholder text remains
  [ ] Proof-read for typos and grammar
  [ ] Leaderboard row is accurate
  
PDF Formatting
  [ ] PDF opens and displays correctly
  [ ] All tables are readable
  [ ] All text is clear (not too small)
  [ ] Page count is 6-8 pages
  [ ] No formatting errors or broken text
  
Data Integrity
  [ ] Artifact size confirmed: 5.191 MB
  [ ] All 15 experiments documented
  [ ] 3 seeds for each configuration shown
  [ ] Standard deviations included
  [ ] No validation data in training (stated)
  
Git Compliance
  [ ] All results pushed to GitHub
  [ ] Commit history shows all phases
  [ ] No sensitive data in repo
  [ ] README or docs explain methodology
  
Academic Standards
  [ ] Figures/tables have captions
  [ ] All sources cited (3-4 papers minimum)
  [ ] Methods section is reproducible
  [ ] Results are honest (report all seeds, not just best)
```

---

## Example Submission Checklist

**File structure before submitting:**
```
hw4-parameter-golf/
├── HW4_REPORT_FINAL.pdf          ← SUBMIT THIS
├── HW4_REPORT_FINAL.md           ← Keep for reference
├── results/
│   └── phase3/                   ← Proves all runs completed
│       ├── final_stack_seed123/
│       ├── final_stack_seed42/
│       ├── final_stack_seed999/
│       ├── rope_only_seed123/
│       ├── rope_only_seed42/
│       └── rope_only_seed999/
└── configs/
    └── stack/
        └── final_stack_seed42.yaml  ← Reference in report
```

**Git status before submitting:**
```bash
$ git log --oneline | head -5
e49c57a Phase 3 Complete: Final stack & leave-one-out ablations
7392b8e Phase 2 ablations complete
...

$ git status
On branch main
Your branch is up to date with 'origin/main'.
Nothing to commit, working tree clean
```

---

Good luck! Your report is ready. 🎯

