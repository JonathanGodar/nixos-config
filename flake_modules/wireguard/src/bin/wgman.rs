use std::{net::Ipv4Addr, path::PathBuf};

use clap::{Args, Command, Parser, Subcommand};
use serde_json::json;

#[derive(Args, Debug)]
struct Config {
    #[arg(short, long)]
    wg_config_file: Option<PathBuf>,
    age_store_path: Option<PathBuf>,
    secrets_file: Option<PathBuf>,
}

#[derive(Parser, Debug)]
struct Cli {
    #[command(flatten)]
    config: Config,

    // #[arg(short, long, value_name = "FILE")]
    // config: Option<PathBuf>,
    #[command(subcommand)]
    command: Commands,
}

#[derive(Subcommand, Debug)]
enum Commands {
    Add {
        host_name: String,
        host_ip: Option<Ipv4Addr>,
    },
    Remove {
        host_name: String,
    },
    Rotate {
        host_name: String,
    },
}

fn add_host() {}

fn main() {
    let cli = Cli::parse();

    dbg!(&cli);

    match cli.command {
        Commands::Add { host_name, host_ip } => {}
        Commands::Remove { host_name } => todo!(),
        Commands::Rotate { host_name } => todo!(),
    }
    println!("hello worlrd");
}
