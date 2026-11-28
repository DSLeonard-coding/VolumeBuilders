branch="${1:-master}"
wget -qO- https://raw.githubusercontent.com/DSLeonard-coding/DSLGetRepos/master/install.sh | DSL_GET_REPO_REF=${branch} sh
#cd demo
#wget -qO- https://raw.githubusercontent.com/DSLeonard-coding/DSLGetRepos/master/install.sh | DSL_GET_REPO_REF=${branch} sh
