snapshot_partitions() {
	if [ -x /usr/sbin/generate-partitions-conf ]; then
		/usr/sbin/generate-partitions-conf "" /etc/partitions.conf
	fi
}

if [ "${SAVE_CONFIG:-0}" -eq 1 ]; then
	snapshot_partitions
fi
