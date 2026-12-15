class Solution:
    def merge(self, intervals: List[List[int]]) -> List[List[int]]:
        if not intervals:
            return []
        result = []
        intervals.sort(key = lambda x : x[0])
        result.append(intervals[0])
        for curr_interval in intervals:
            if curr_interval[0] <= result[-1][1]:
                # if 
                result[-1][1] = max(curr_interval[1], result[-1][1])
            else:
                result.append(curr_interval)
        return result