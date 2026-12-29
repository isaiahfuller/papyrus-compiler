module tests

import os

fn test_cli_number_output() ! {
	dir := os.join_path(os.temp_dir(), 'papyrus-cli-${os.getpid()}')
	os.mkdir(dir)!
	defer {
		os.rmdir_all(dir) or {}
	}
	compiler := os.quoted_path(os.join_path(dir, 'papyrus.exe'))
	build := os.execute('${os.quoted_path(@VEXE)} -o ${compiler} compiler.v')
	assert build.exit_code == 0, build.output

	source := os.join_path(dir, 'Numbers.psc')
	cmd := '${compiler} compile -nocache -i ${os.quoted_path(source)} -o ${os.quoted_path(dir)}'
	os.write_file(source, 'Scriptname Numbers\nFloat value = 5.5\n')!
	valid := os.execute(cmd)
	assert valid.exit_code == 0, valid.output
	last := valid.output.trim_space().split_into_lines().last()
	assert last.starts_with('finish ') && last.ends_with(' ms'), last
	assert last.all_after('finish ')[0].is_digit(), last

	os.write_file(source, 'Scriptname Numbers\nInt value = 0x1GZ\n')!
	invalid := os.execute(cmd)
	assert invalid.exit_code != 0
	assert invalid.output.contains('this hexadecimal number has unsuitable digit `G`'), invalid.output
}
