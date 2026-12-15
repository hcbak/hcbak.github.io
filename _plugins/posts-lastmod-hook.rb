#!/usr/bin/env ruby
#
# 포스트의 git 기록으로 last_modified_at 을 정한다.
#
# 폴더 이동이나 front matter 키 이름 변경 같은 일괄 작업이 수정일을 덮어쓰지 않도록 아래 커밋은 수정으로 세지 않는다.
# - 그 포스트의 이름이 바뀐 커밋 (--diff-filter=r). 같은 커밋에서 내용을 함께 고쳐도 세지 않는다.
# - MECHANICAL_REV_LIST 의 커밋
# --follow 로 이름이 바뀌기 전 기록까지 보므로, 포스트를 옮길 때는 git 이 rename 으로 알아볼 만큼만 내용을 고친다.

MECHANICAL_REV_LIST = [
  "ba983af80c5a8d1560582e424ec534b87b1ed303", # img_path → media_subpath
].freeze

Jekyll::Hooks.register :posts, :post_init do |post|
  log = IO.popen(
    ["git", "-C", post.site.source, "log", "--follow", "--diff-filter=r",
     "--format=%H %ad", "--date=iso", "--", post.path],
    &:read
  )

  commit_list = log.lines.map { |line| line.chomp.split(" ", 2) }
  commit_list.reject! { |rev, _| MECHANICAL_REV_LIST.include?(rev) }

  post.data["last_modified_at"] = commit_list.first[1] if commit_list.size > 1
end
