# SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
#
# SPDX-License-Identifier: Apache-2.0

%global srcname titan-statutory-mcp-gate

Name:           python-%{srcname}
Version:        1.0.1
Release:        1%{?dist}
Summary:        Stateless statutory applicability and Ed25519 work-paper MCP gate

License:        Apache-2.0
URL:            https://titancapitalforensics.com/
Source0:        %{srcname}-%{version}.tar.gz

BuildArch:      noarch
BuildRequires:  python3-devel
BuildRequires:  pyproject-rpm-macros
BuildRequires:  python3-setuptools
BuildRequires:  python3-pip
BuildRequires:  python3-wheel
BuildRequires:  python3-cryptography >= 42.0.0
BuildRequires:  python3-pytest

%global _description %{expand:
Stateless Model Context Protocol (MCP) diagnostic server providing US, EU,
and UAE statutory applicability screening, schema readiness validation, and
Ed25519 work-paper hash verification.}

%description %_description

%package -n python3-%{srcname}
Summary:        %{summary}
Requires:       python3-cryptography >= 42.0.0

%description -n python3-%{srcname} %_description

%prep
%autosetup -n %{srcname}-%{version}

%build
%pyproject_wheel

%install
%pyproject_install
%pyproject_save_files titan_statutory_mcp_gate

%check
%pytest -v -W error

%files -n python3-%{srcname} -f %{pyproject_files}
%license LICENSE
%doc README.md CHANGELOG.md
%{_bindir}/titan-statutory-mcp-gate

%changelog
* Tue Dec 01 2026 TITAN Capital Forensics LLC <audit@titancapitalforensics.com> - 1.0.1-1
- Initial Fedora 42 noarch RPM specification for titan-statutory-mcp-gate v1.0.1.
