require "test_helper"

# /public に置いた静的ファイルがそのまま配信されることを確かめるテスト。
class PublicFilesTest < ActionDispatch::IntegrationTest
  # トップページとして public/index.html が返ることを確かめる。
  #
  # 戻り値:: なし
  test "ルートで Slant のトップページが返る" do
    get "/"

    assert_response :success
    assert_includes response.body, "<title>Slant"
  end

  # HTML 以外の静的ファイルも正しい Content-Type で返ることを確かめる。
  #
  # 戻り値:: なし
  test "CSS と JavaScript と画像が返る" do
    { "/css/style.css" => "text/css", "/js/main.js" => "text/javascript", "/images/logo.png" => "image/png" }
      .each do |path, content_type|
        get path

        assert_response :success, path
        assert_equal content_type, response.media_type, path
      end
  end

  # robots.txt ですべてのクローラーを拒否していることを確かめる。
  #
  # 戻り値:: なし
  test "robots.txt でサイト全体へのクロールを禁止している" do
    get "/robots.txt"

    assert_response :success
    assert_match %r{^User-agent: \*$}, response.body
    assert_match %r{^Disallow: /$}, response.body
  end

  # 存在しないファイルには 404 を返すことを確かめる。
  #
  # 戻り値:: なし
  test "存在しないファイルは 404 になる" do
    get "/no-such-file.html"

    assert_response :not_found
  end
end
