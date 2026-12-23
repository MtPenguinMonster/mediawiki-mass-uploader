#!/bin/bash

USERNAME="Username"
USERPASS="Password"
WIKIAPI="API Url"
folder="/tmp"

FILENAME=$2
FILEPATH=$1
TEXT=$3

cookie_jar="${folder}/wikicj"
rm $cookie_jar

#Will store file in wikifile
echo "UTF8 check: ☠"
#################login
echo "Logging into $WIKIAPI as $USERNAME..."

###############
#Login part 1
#printf "%s" "Logging in (1/2)..."
echo "Get login token..."
CR=$(curl -S \
	--location \
	--retry 2 \
	--retry-delay 5 \
	--cookie-jar $cookie_jar \
	--user-agent "Curl Shell Script" \
	--keepalive-time 60 \
	--header "Accept-Language: en-us" \
	--header "Connection: keep-alive" \
	--compressed \
	--request "GET" "${WIKIAPI}?action=query&meta=tokens&type=login&format=json")

echo "$CR" | jq .

rm ${folder}/login.json
echo "$CR" > ${folder}/login.json
TOKEN=$(jq --raw-output '.query.tokens.logintoken'  ${folder}/login.json)

if [ "$TOKEN" == "null" ]; then
	echo "Getting a login token failed."
	exit
else
	echo "Login token is $TOKEN"
	echo "-----"
fi

###############
#Login part 2
echo "Logging"
CR=$(curl -S \
	--location \
	--cookie $cookie_jar \
	--cookie-jar $cookie_jar_login \
	--user-agent "Curl Shell Script" \
	--keepalive-time 60 \
	--header "Accept-Language: en-us" \
	--header "Connection: keep-alive" \
	--compressed \
	--form "action=login" \
	--form "lgname=${USERNAME}" \
	--form "lgpassword=${USERPASS}" \
	--form "lgtoken=${TOKEN}" \
	--form "format=json" \
	--request "POST" "${WIKIAPI}")

echo "$CR" | jq .

STATUS=$(echo $CR | jq '.login.result')
if [[ $STATUS == *"Success"* ]]; then
	echo "Successfully logged in as $USERNAME, STATUS is $STATUS."
	echo "-----"
else
	echo "Unable to login, is logintoken ${TOKEN} correct?"
	exit
fi

#########
echo "Get right of bot..."
CR=$(curl -S \
	--location \
	--retry 2 \
	--retry-delay 5 \
	--cookie $cookie_jar_login \
	--user-agent "Curl Shell Script" \
	--keepalive-time 60 \
	--header "Accept-Language: en-us" \
	--header "Connection: keep-alive" \
	--compressed \
	--request "GET" "${WIKIAPI}?action=query&meta=userinfo&uiprop=rights&format=json")

echo "$CR" | jq .

# Get an edit token
echo "Fetching edit token..."

CR=$(curl -S \
	--location \
	--cookie $cookie_jar_login \
	--user-agent "Curl Shell Script" \
	--keepalive-time 60 \
	--header "Accept-Language: en-us" \
	--header "Connection: keep-alive" \
	--compressed \
	--request "GET" "${WIKIAPI}?action=query&meta=tokens&format=json")

echo "$CR" | jq .
echo "$CR" > ${folder}/edittoken.json
EDITTOKEN=$(jq --raw-output '.query.tokens.csrftoken' ${folder}/edittoken.json)
rm ${folder}/edittoken.json

# Remove carriage return!
if [[ $EDITTOKEN == *"+\\"* ]]; then
	echo "Edit token is: $EDITTOKEN"
else
	echo "Edit token not set."
	exit
fi

############
echo "Uploading..."

CR=$(curl -S \
	--location \
	--cookie $cookie_jar_login \
	--user-agent "Curl Shell Script" \
	--keepalive-time 60 \
	--header "Accept-Language: en-us" \
	--header "Connection: keep-alive" \
	--header "Expect:" \
	--form "action=upload" \
	--form "format=json" \
	--form "token=${EDITTOKEN}" \
	--form "filename=${FILENAME}" \
	--form "file=@${FILEPATH}" \
        --form "text=${TEXT}" \
        --form "comment=Uploaded with Penguin's Special Mass Uploader" \
	--form "ignorewarnings=yes" \
	--request "POST" "${WIKIAPI}")

echo "$CR" | jq .
