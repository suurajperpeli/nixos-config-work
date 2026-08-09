
{config, pkgs, pkgsUnstable, inputs, ...}:

{

	fonts.packages = with pkgs; [
		nerd-fonts.jetbrains-mono
	];

}
