# frozen_string_literal: true
# The display_names of the start-points the tests run, as the
# languages-start-points manifests key them (and hence as the generated
# fixture test/data/languages_start_points.manifests.json keys them).
# The manifests report versions in separate fields, so these keys carry
# none. Each constant names a start-point, not an OS: which OS an image
# is built on is mapped in test_base.rb and pinned by os_image_test.rb.
# test/dependent_display_names.rb lists every constant here.
module DisplayNames
  C_ASSERT = 'C (gcc), assert'
  RUBY_APPROVAL = 'Ruby, Approval'
  PERL_TESTSIMPLE = 'Perl, Test::Simple'
  CLANG_ASSERT = 'C (clang), assert'
end
