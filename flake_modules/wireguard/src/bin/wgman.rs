use std::{
    fmt::Display,
    fs::File,
    io::Write,
    net::Ipv4Addr,
    path::{Path, PathBuf},
    process::{Command, Stdio},
    str::FromStr,
};

use clap::{Args, Parser, Subcommand, ValueEnum};
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Serialize, Deserialize)]
struct PublicEndpoint {
    domain: String,
    port: u16,
}

impl Display for PublicEndpoint {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{}:{}", self.domain, self.port)
    }
}

impl FromStr for PublicEndpoint {
    type Err = String;

    fn from_str(s: &str) -> Result<Self, Self::Err> {
        let (domain, port) = s
            .rsplit_once(":")
            .ok_or("Provide endpoint in the format <url>:<port>")?;

        Ok(Self {
            domain: domain.into(),
            port: port
                .parse()
                .map_err(|_| "Port not able to be parsed into u16 :(")?,
        })
    }
}

#[derive(Debug, Serialize, Deserialize, Clone)]
struct WgNetworkEntry {
    hostname: String,
    host_ip: Ipv4Addr,
    public_key: String,

    // The domain on which the endpoint is reachable
    public_endpoint: Option<PublicEndpoint>,
}

#[derive(ValueEnum, Clone, Debug)]
enum AddCommandOutputOptions {
    WgConfig,
    PrivateKey,
}

#[derive(Args, Debug)]
struct Config {
    #[arg(short, long)]
    #[arg(default_value = "./flake_modules/wireguard/wg_network.json")]
    wg_config_file: PathBuf,
    // #[arg(default_value = "./secrets/")]
    // age_store_path: PathBuf,
    // #[arg(default_value = "./secrets/.json")]
    // secrets_file: PathBuf,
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
        hostname: String,
        host_ip: Option<Ipv4Addr>,

        #[arg(default_value = "private-key", short)]
        output_type: AddCommandOutputOptions,

        #[arg[short]]
        public_endpoint: Option<PublicEndpoint>,
    },
    Remove {
        hostname: String,
    },
    Rotate {
        hostname: String,
    },
}

fn run_command(command: &mut Command) -> String {
    String::from_utf8(command.output().unwrap().stdout).unwrap()
}

fn get_pub_key(pk: &str) -> String {
    let mut process = Command::new("wg")
        .arg("pubkey")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .spawn()
        .unwrap();

    process
        .stdin
        .take()
        .unwrap()
        .write_all(pk.as_bytes())
        .unwrap();

    let pubkey = String::from_utf8(process.wait_with_output().unwrap().stdout).unwrap();

    return pubkey;
}

// TODO Yea, yea should return error but i ccannot be bothered right now
fn read_wg_network_file(file_path: &Path) -> Vec<WgNetworkEntry> {
    let maybe_file = File::open(file_path).map_err(|e| e.kind());

    let wg_hosts: Vec<WgNetworkEntry> = if let Ok(file) = maybe_file {
        serde_json::from_reader(file).unwrap()
    } else {
        vec![]
    };

    return wg_hosts;
}

fn add_host(
    config: &Config,
    hostname: String,
    maybe_host_ip: Option<Ipv4Addr>,
    maybe_public_endpoint: Option<PublicEndpoint>,
) -> Option<(String, WgNetworkEntry)> {
    let mut wg_hosts = read_wg_network_file(&config.wg_config_file);

    if wg_hosts.iter().find(|e| e.hostname == hostname).is_some() {
        panic!("Host \"{hostname}\" already exits, aborting.");
    }

    let host_ip = if let Some(host_ip) = maybe_host_ip {
        if wg_hosts.iter().find(|ip| ip.host_ip == host_ip).is_some() {
            println!("The host ip is already taken");
            return None;
        }

        host_ip
    } else {
        let a = wg_hosts
            .iter()
            .map(|a| a.host_ip)
            .max()
            .expect("No ips available in the host file, unable to auto select host ip");

        // Ew but okay. Jumping subnets and stuff.
        let a = (u32::from(a) + 1).into();
        a
    };

    let pk: String = run_command(Command::new("wg").arg("genkey")).trim().into();
    let public_key: String = get_pub_key(&pk).trim().into();
    let entry = WgNetworkEntry {
        hostname,
        host_ip,
        public_key,
        public_endpoint: maybe_public_endpoint,
    };

    wg_hosts.push(entry.clone());

    serde_json::to_writer_pretty(File::create(&config.wg_config_file).unwrap(), &wg_hosts).unwrap();

    return Some((pk, entry));
}

fn main() {
    let cli = Cli::parse();

    match cli.command {
        Commands::Add {
            hostname,
            host_ip,
            public_endpoint,
            output_type,
        } => {
            let (priv_key, wg_network_entry) =
                add_host(&cli.config, hostname, host_ip, public_endpoint)
                    .expect("unable to create add host.");

            if let AddCommandOutputOptions::PrivateKey = output_type {
                println!("{priv_key}");
                return;
            }

            let host_ip = wg_network_entry.host_ip;

            let hosts = read_wg_network_file(&cli.config.wg_config_file);

            let hub = hosts
                .into_iter()
                .find(|a| a.public_endpoint.is_some())
                .expect(
                    "Cannot generate config since there is no node with public endpoint specified",
                );

            let peers_str = if hub.host_ip != host_ip {
                format!(
                    "
[Peer]
PublicKey = {}
Endpoint = {}
AllowedIPs = {}/24
                ",
                    hub.public_key,
                    hub.public_endpoint.as_ref().unwrap(),
                    hub.host_ip,
                )
            } else {
                panic!("Generating config file for hub is not supported");
            };

            println!(
                "
[Interface]
PrivateKey = {priv_key}
Address = {host_ip}

{peers_str}
            "
            );
        }
        Commands::Remove { hostname: _ } => todo!(),
        Commands::Rotate { hostname: _ } => todo!(),
    }
}
