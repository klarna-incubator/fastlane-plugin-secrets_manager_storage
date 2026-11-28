describe "secrets_manager storage mode" do
  it "adds its options to match once" do
    keys = Match::Options.available_options.map(&:key)

    %i[secrets_manager_path_prefix secrets_manager_tags secrets_manager_region].each do |key|
      expect(keys.count(key)).to eq(1)
    end
  end

  it "is accepted as a match storage_mode" do
    config =
      FastlaneCore::Configuration.create(
        Match::Options.available_options,
        { storage_mode: "secrets_manager", secrets_manager_region: "eu-west-1" },
      )

    expect(config[:storage_mode]).to eq("secrets_manager")
    expect(config[:secrets_manager_region]).to eq("eu-west-1")
  end

  it "is offered by match init" do
    expect(Match::Setup.new.storage_options).to include("secrets_manager")
  end
end
