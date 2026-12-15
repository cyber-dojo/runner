require_relative '../test_base'
require_server_lib 'tgz'
require_server_lib 'tarfile_writer'

module Dual
  class RunRedAmberGreenTest < TestBase

    c_assert_test 'c7Bd56', %w[red] do
      stub(:red)
      run_cyber_dojo_sh(client_rag_lambda)
      assert red?, run_result
      on_client do
        # simplecov:disable
        expected_stdout = ''
        expected_stderr = [
          "test: hiker.tests.c:7: life_the_universe_and_everything: Assertion `answer() == 42' failed.",
          'make: *** [makefile:24: test.output] Aborted'
        ]
        expected_status = '2'

        assert_equal expected_stdout, stdout, :stdout
        expected_stderr.each do |line|
          diagnostic = "Expected stderr to include the line #{line}\n#{stderr}"
          assert stderr.include?(line), diagnostic
        end
        assert_equal expected_status, status, :status
        # simplecov:enable
      end
    end

    # - - - - - - - - - - - - - - - - -

    c_assert_test 'c7Bd57', %w[amber] do
      stub(:amber)
      run_cyber_dojo_sh_with_edit('hiker.c', '6 * 9', '6 * 9s')
      assert amber?, run_result
      on_client do
        # simplecov:disable
        expected_stdout = ''
        expected_stderr = [
          "hiker.c:5:16: error: invalid suffix 's' on integer constant",
          'make: *** [makefile:27: test] Error 1'
        ]
        expected_status = '2'

        assert_equal expected_stdout, stdout, :stdout
        expected_stderr.each do |line|
          diagnostic = "Expected stderr to include the line #{line}\n#{stderr}"
          assert stderr.include?(line), diagnostic
        end
        assert_equal expected_status, status, :status
        # simplecov:enable
      end
    end

    # - - - - - - - - - - - - - - - - -

    c_assert_test 'c7Bd58', %w[green] do
      stub(:green)
      run_cyber_dojo_sh_with_edit('hiker.c', '6 * 9', '6 * 7')
      assert green?, run_result
      on_client do
        # simplecov:disable
        assert_equal "All tests passed\n", stdout
        expected_stderr =
          "(INFO) Reading coverage data...\n" \
          "(INFO) Writing coverage report...\n"
        assert_equal expected_stderr, stderr
        assert_equal '0', status
        # simplecov:enable
      end
    end

    private

    def stub(colour)
      on_client do
        # simplecov:disable
        set_context
        # simplecov:enable
      end
      on_server do
        # simplecov:disable
        stdout_tgz = TGZ.of({ 'stderr' => 'any' })
        # The rag-lambda arrives as a tar, being what the daemon's archive
        # endpoint answers when TrafficLight reads it out of the image.
        tar = TarFile::Writer.new
        tar.write('red_amber_green.rb', "lambda{|stdout,stderr,status| '#{colour}' }")
        set_context(
          logger: StdoutLoggerSpy.new,
          docker: DockerDaemonStub.new(stdout: stdout_tgz, archive: tar.tar_file)
        )
        images.add(image_name)
        # simplecov:enable
      end
    end

    # - - - - - - - - - - - - - - - - -

    def run_cyber_dojo_sh_with_edit(filename, from, to)
      file = starting_files[filename]
      run_cyber_dojo_sh({
                          changed: { filename => file.sub(from, to) },
                          max_seconds: 5
                        }.merge(client_rag_lambda))
    end

    # - - - - - - - - - - - - - - - - -

    # On the client the real runner colours the run, and the language image
    # carries no rag-lambda file, so the manifest's rag_lambda is sent, as web
    # sends it. On the server the stub's archive supplies the colour instead.
    def client_rag_lambda
      args = {}
      on_client { args[:rag_lambda] = manifest['rag_lambda'] }
      args
    end
  end
end
