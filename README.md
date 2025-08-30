# Another Notes App to Markdown

Converts exported JSON from [Another Notes App](https://github.com/maltaisn/another-notes-app) for Android to Markdown files.

## Usage

```bash
ruby export.rb <json_file_path>
```

## Usage

1. Export your notes as JSON from Another Notes App on Android
2. Run the script with the JSON file as argument
3. Markdown files are created in `export/YYYY-MM-DD/` directory

Each note becomes a separate `.md` file named after the note's title.

## Automation

`do_export.sh` can be modified and added to cron to automate exports.
