class Solution:
    def lengthOfLongestSubstring(self, s: str) -> int:
        if not s:
            return 0
        l = 0
        r = 1
        res = 1
        seen = set(s[l])
        while r < len(s):
            if s[r] not in seen:
                seen.add(s[r])
                r += 1
                res = max(res, r - l)
            else:
                seen.remove(s[l])
                l += 1
        return res