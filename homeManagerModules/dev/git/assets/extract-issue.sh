#!/bin/bash

# Use either the first passed argument or simply extract from git itself
BRANCH_NAME=$1
if [[ -z "$BRANCH_NAME" ]]; then
   BRANCH_NAME=$(git rev-parse --abbrev-ref HEAD)
fi

# Check if the branch has the issue number prefixed
# e.g. 123-my-issue or feature/123-my-issue
PREFIX_REGEX='^(.*/)?([0-9]+)-'
if [[ $BRANCH_NAME =~ $PREFIX_REGEX ]]; then
    echo "#${BASH_REMATCH[2]}"
    exit 0
fi

# Check if the branch has the issue number as a suffix
# e.g. my-issue-123 or feature/my-issue-123
SUFFIX_REGEX='-([0-9]+)$'
if [[ $BRANCH_NAME =~ $SUFFIX_REGEX ]]; then
    echo "#${BASH_REMATCH[1]}"
    exit 0
fi

exit 0