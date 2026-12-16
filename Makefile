antivirus: quarantine_file #do:must do first
	bash antivirusd.sh files quarantine 5
quarantine_file:
	mkdir -p quarantine
restore:quarantine_file
	bash restore.sh files quarantine
