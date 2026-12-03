squash-branch () {
	if [ -z "$1" ]
	then
		echo "No argument for branch supplied"
		echo "Example: staging, new-staging"
		return 0
	fi
	export remote=origin
	export master_branch=$(git remote show origin | sed -n '/HEAD branch/s/.*: //p')
	export staging_branch="$1"
	export current_branch=$(git rev-parse --abbrev-ref HEAD)
	export number_of_commits=$(git log $master_branch..$current_branch --pretty=oneline | wc -l | sed 's/ //g')
	export squash_branch=squash_$(date +%Y%m%d%H%M%S)
	git checkout -b $squash_branch
	git reset --soft HEAD~$number_of_commits
	git commit -am "Squash commit of branch $current_branch"
	export squash_commit=$(git rev-parse HEAD)
	git checkout $current_branch
	git checkout $staging_branch
	git pull --rebase
	git reset --hard origin/$staging_branch
	export commit_for_revert=$(git log \
        --graph \
        --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' \
        --abbrev-commit \
    | grep $current_branch | head -n 1 | grep -v Revert | awk {'print $2'})
	if [ -z $commit_for_revert ]
	then
		git cherry-pick $squash_commit && git push
	else
		git revert --no-edit $commit_for_revert
		git cherry-pick $squash_commit && git push
	fi
}
