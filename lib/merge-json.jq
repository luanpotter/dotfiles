# jq -s --slurpfile repo REPO --arg part managed|local -f merge-json.jq TARGET
# Merges the repo's JSON object into the app's copy (TARGET, slurped: empty
# when missing) and prints one part of the top-level object:
#   managed  the repo's keys, in repo order, with repo values
#   local    keys only the app has, in the app's order
# Objects under a managed key merge the same way: the repo's keys first, then
# the app's own; anything else (arrays, scalars) is the repo's value.

def merged($app):
	if type == "object" and ($app | type) == "object" then
		. as $repo
		| (reduce ($repo | keys_unsorted[]) as $k ({}; .[$k] = ($repo[$k] | merged($app[$k]))))
		+ (reduce (($app | keys_unsorted) - ($repo | keys_unsorted))[] as $k ({}; .[$k] = $app[$k]))
	else
		.
	end;

(.[0] // {}) as $app
| $repo[0] as $repo
| $repo
| merged($app)
| with_entries(select(.key as $k | ($repo | has($k)) == ($part == "managed")))
