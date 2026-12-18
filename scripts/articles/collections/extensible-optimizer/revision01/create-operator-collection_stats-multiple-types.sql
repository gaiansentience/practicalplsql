create operator collection_stats
binding 
(numbers_nt) return numbers_nt using collection_stats_object.get,
(strings10_nt) return strings10_nt using collection_stats_object.get,
(strings100_nt) return strings100_nt using collection_stats_object.get,
(strings_nt) return strings_nt using collection_stats_object.get
/
