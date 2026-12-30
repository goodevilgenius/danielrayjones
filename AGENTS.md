# Agent Guidelines for danielrayjones.com Repository

This repository hosts a personal web developer resume website, built using Hugo, a static site generator.

## Project Structure:
- **Content:** All website content is located in the `content/` directory.
  - The main web resume content is specifically within `content/web/`.
    - Individual sections of the resume are organized as markdown files under the `sections` folder (e.g., `head-005-contact.md`, `foot-015-edu.md`).
    - Structured data for some sections are under the `data` folder. Currently, this includes `jobs.yaml` which includes employment history, and `projects.toml` which includes open source projects.
- **Theme:** The custom theme used for this Hugo site is located in `themes/hello-friend-ng/`.
- **Configuration:** The main Hugo configuration file is `hugo.toml` in the repository root.

## Key Instructions for Agents:
- **Content Modifications:** When modifying website content, focus on the markdown files within `content/`.
- **Styling/Theming:** For any styling or theme-related changes, investigate the `themes/hello-friend-ng/` directory and additional layout files under layouts/
- **Hugo Build Process:** Remember this is a static site. Changes to content or theme require a Hugo build to reflect on the live site. (Agents do not need to run the build, but should be aware of it).
- **File Types:** Prioritize editing existing markdown (`.md`) and HTML (`.html`) files for content and layout, and SCSS (`.scss`) for styling. If we decide to add any dynamic functionality, it can be added with javascript in the assets/js/ folder.

In additional to modifying the site itself, You will also contribute to the content of the resume, ensure it's well optimized for ATS systems, and highlights the user's experience well.

When asked to optimize the resume, you should focus on the sections under `content/web/sections` and the data files under `content/web/data`.

When asked to optimize the layout for ATS systems and job applications, you should focus on the print layout, `layouts/_default/web-resume.resume.html` and the partials under `layouts/_partials/`: `jobs.resume.html` and `projects.resume.html`.

**Resume length:** When updating the resume, ensure the resulting resume PDF is no more than four pages (check with `task info` after generating it with `task pdf`). An overly verbose professional summary can push the Work Experience section onto the second page, so shortening the summary (`content/web/sections/head-007-summary.md`) by a bit can often decrease the page count. The next step in shortening the page count is compressing older jobs in `content/web/data/jobs.yaml` by removing less relevant information.

## Development Commands (Taskfile)
This repo uses [Task](https://taskfile.dev) (`task`) with `Taskfile.yml` for common workflows.

- `task build` — Build the site into `public/` (`hugo --cleanDestinationDir --destination public`).
- `task serve` — Start a Hugo dev server via `systemd-run` on port `3434` and write service info to `server.json`.
- `task kill` — Stop the Hugo server started by `task serve` and remove `server.json`.
- `task pdf` — Generate the resume PDF at `content/web/dan-jones-resume.pdf` using WeasyPrint: runs `task build` (Hugo into `public/`), then the internal `task pdf-make` runs `weasyprint public/web/dan-jones-resume.html ./content/web/dan-jones-resume.pdf`. No Hugo server or headless browser is needed (WeasyPrint must be installed). The print resume and cover-letter templates embed their CSS inline (`<style>`) so the built HTML files are self-contained for WeasyPrint.
- `task coverpdf` — Generate the cover letter PDF at `content/cover-letter.pdf` using WeasyPrint, from the built `public/cover-letter/index.html`. Requires a page at `content/cover-letter.md`; builds the site first with `--buildDrafts` (so the draft sample cover letter is included). No server needed.
- `task info` — Print general info for the resume PDF at `content/web/dan-jones-resume.pdf` via `pdfinfo` (Poppler), including the number of pages and page size. Requires the PDF to already exist (run `task pdf` first); no server needed.
- `task text` — Print a plain-text version of the resume PDF (`pdftotext -layout` on `content/web/dan-jones-resume.pdf`), with the page number prefixed at the beginning of each line (e.g. `2: ...`). Handy for checking what a PDF/ATS parser will extract, and for seeing which content lands on which page. Requires the PDF to already exist; no server needed.
- `task clean` — Remove generated files: runs `task clean-content`, `task clean-resources`, and `task clean-public` (see below).
- `task clean-content` — Remove generated/ignored files from `content/` (e.g. the generated resume and cover-letter PDFs, `content/web/dan-jones-resume.pdf` and `content/cover-letter.pdf`). Regenerate them afterwards with `task pdf`/`task coverpdf` if needed.
- `task clean-public` — Remove generated/ignored files from `public/` (the built site).
- `task clean-resources` — Remove generated/ignored files from `resources/` (Hugo's generated cache, e.g. `resources/_gen/`).

  The `clean*` tasks delete only untracked, git-ignored files (`git ls-files --others --ignored --exclude-standard <folder>`, via the internal `task clean-folder` helper, `rm -v` so deletions are listed); tracked files are never touched.

## Git Commit Guidelines
- **Format**: Prepend commit messages with a gitmoji emoji (see https://gitmoji.dev)
- **Style**: Write detailed commit messages that explain what changed and why
- **Examples**: `💬 Update skills section` or `💄 Fix some styling around skills`
