module builder

import os

fn test_cache_timestamp_round_trip() {
	path := os.join_path(os.temp_dir(), 'papyrus-cache-${os.getpid()}.obj')
	defer {
		os.rm(path) or {}
	}
	cache := &CacheFile{
		last_mod_time: i64(5_000_000_123)
	}
	write_cache(path, cache)
	assert read_cache(path).last_mod_time == cache.last_mod_time
}
