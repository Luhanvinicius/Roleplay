# DataStoreService

## Throttling Limits

DataStore requests are throttled per-server. The budget is:

| Operation | Budget per minute |
|-----------|------------------|
| GetAsync | 60 + numPlayers × 10 |
| SetAsync | 60 + numPlayers × 10 |
| UpdateAsync | 60 + numPlayers × 10 |
| RemoveAsync | 60 + numPlayers × 10 |
| GetSortedAsync | 5 + numPlayers × 2 |
| ListKeysAsync | 5 + numPlayers × 2 |

- `numPlayers` = players in that specific server, not the whole game
- Each key can only be updated once every 6 seconds
- Key max length: 50 characters
- Value max size: 4 MB (serialized JSON)
- Data store name max length: 50 characters

## ALWAYS Use pcall

DataStore calls are HTTP requests that **will** fail. Network errors, throttling, and service outages are normal.

```luau
local ok, result = pcall(function()
    return store:GetAsync(key)
end)
if not ok then
    warn(`DataStore error: {result}`)
    -- Handle the failure (retry, use cached data, etc.)
end
```

## UpdateAsync vs SetAsync

**ALWAYS prefer UpdateAsync** for data that can be modified concurrently:

```luau
-- GOOD: UpdateAsync reads the current value, transforms it, and writes atomically
store:UpdateAsync(key, function(currentData)
    currentData = currentData or { coins = 0 }
    currentData.coins += rewardAmount
    return currentData
end)

-- BAD: SetAsync can overwrite data from another server
local data = store:GetAsync(key)  -- Another server could write between these two calls
data.coins += rewardAmount
store:SetAsync(key, data)         -- Overwrites the other server's changes
```

Use SetAsync ONLY for:
- Initial data creation where no prior value exists
- Complete data replacement where you intentionally want to overwrite

## Session Locking Pattern

Prevents data corruption when a player joins a new server before the old one finishes saving:

```luau
local LOCK_EXPIRE = 1800 -- 30 minutes

store:UpdateAsync(key, function(data)
    if data and data._lockServerId and data._lockServerId ~= game.JobId then
        local lockAge = os.time() - (data._lockTime or 0)
        if lockAge < LOCK_EXPIRE then
            return nil -- Abort: another server owns this data
        end
    end
    -- Claim the lock
    data = data or {}
    data._lockServerId = game.JobId
    data._lockTime = os.time()
    return data
end)
```

## Retry with Exponential Backoff

```luau
local function retryAsync<T>(callback: () -> T, maxRetries: number?): (boolean, T | string)
    local retries = maxRetries or 3
    for attempt = 1, retries do
        local ok, result = pcall(callback)
        if ok then
            return true, result
        end
        if attempt < retries then
            task.wait(2 ^ attempt) -- 2s, 4s, 8s
        else
            return false, result
        end
    end
    return false, "Max retries exceeded" :: any
end
```

## BindToClose for Saving on Shutdown

```luau
game:BindToClose(function()
    -- You have ~30 seconds before the server shuts down
    local threads = {}
    for _, player in Players:GetPlayers() do
        table.insert(threads, task.spawn(function()
            savePlayerData(player)
        end))
    end
    -- Wait for all saves to complete
    for _, thread in threads do
        if coroutine.status(thread) ~= "dead" then
            task.wait()
        end
    end
end)
```

## Anti-Patterns

- **No batch operations**: You cannot get/set multiple keys in one call. Loop through them individually
- **No queries**: You cannot search by value. Use OrderedDataStore or maintain your own index
- **No transactions across keys**: UpdateAsync is atomic for ONE key only
- **No partial updates**: You must read the full value and write the full value back
- **NEVER store Instance references**: They cannot be serialized. Store names/paths instead
- **NEVER use player.Name as the key**: Names can change. Use `player.UserId`
