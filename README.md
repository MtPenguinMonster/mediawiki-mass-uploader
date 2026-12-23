# mediawiki-mass-uploader
A tool for uploading a lot of files to a wiki at once

## Usage
### Step 1
First, clone this repository in order to download the scripts

### Step 2
Make sure you have the dependencies `curl` and `jq`. Make sure that you can run both shell scripts.

### Step 3
Open the file `upload.sh`. At the top of this file, there are a few variables that you will need to change, namely `USERNAME`, `USERPASS`, and `WIKIAPI`.

* Change the value of `USERNAME` to your username
* Change the value of `USERPASS` to your password
* Change the value of `WIKIAPI` to your wiki's API url. This will be a URL that ends in "api.php". For example, the [Attu Project wiki](https://attuproject.org) has the url `https://attuproject.org/api.php`.

### Step 4
In the folder called "up", place every file that you want to upload. Tieteran.webp has been placed there as an example.

### Step 5
Run `massupload.sh` to upload a bunch of files to the wiki.

## Common Errors
### Permission Denied
This means that you haven't given permission for both shell scripts to run. This can be fixed using `chmod`:
```
$ chmod +x upload.sh
$ chmod +x massupload.sh
```
