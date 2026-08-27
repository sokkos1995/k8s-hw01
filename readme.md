# ДЗ 01. Kubernetes. Причины появления. Команда kubectl

Развёртывание тестовой среды: прерываемая ВМ в Yandex Cloud (Terraform) + установка MicroK8s / kubectl (Ansible).

## Структура

```
hw/hw01/
├── terraform/     # ВМ, сеть, security group, inventory для Ansible
└── ansible/       # playbook: microk8s, kubectl, dashboard, certs
```

## 1. Поднять ВМ (Terraform)

Нужны: `~/.authorized_key.json`, публичный ключ `~/.ssh/id_ed25519.pub`.

```bash
cd terraform
terraform init
terraform apply
```

После apply:

- в output будет команда SSH — `ssh_connection`
- сгенерируется `terraform/inventory.ini` для Ansible

Подключение:

```bash
terraform output -raw ssh_connection
# или скопировать значение и выполнить
```

## 2. Донастройка ВМ (Ansible)

После того как ВМ отвечает по SSH:

```bash
cd ../ansible
ansible-playbook playbook.yml
```

Плейбук устанавливает:

- `snapd`, `curl` и сопутствующие пакеты
- MicroK8s (`snap install microk8s --classic`)
- пользователя `ubuntu` в группу `microk8s`, права на `~/.kube`
- `kubectl` (бинарник со stable-релиза) + bash-completion
- addon `dashboard`
- внешний IP в `csr.conf.template` и `microk8s refresh-certs --cert front-proxy-client.crt`
- kubeconfig в `~ubuntu/.kube/config`

## 3. Проверка на ВМ

```bash
# по SSH на ВМ
microk8s status --wait-ready
microk8s kubectl get nodes
kubectl get nodes
```

## 4. Локальный kubectl и dashboard (задание 2)

В новой MicroK8s dashboard живёт в namespace `kubernetes-dashboard` (не `kube-system`).
`microk8s config` по умолчанию пишет **внутренний** IP — его нужно заменить на внешний.

```bash
EXTERNAL_IP=$(cd ../terraform && terraform output -raw external_ip)

ssh ubuntu@${EXTERNAL_IP} "microk8s config" \
  | sed "s#https://[^:]*:16443#https://${EXTERNAL_IP}:16443#" \
  > ~/.kube/config-microk8s

export KUBECONFIG=~/.kube/config-microk8s
kubectl get nodes
```

Port-forward dashboard (на ВМ или локально через kubeconfig):

```bash
kubectl -n kubernetes-dashboard port-forward svc/kubernetes-dashboard-kong-proxy 10443:443
```

Открыть в браузере: `https://127.0.0.1:10443`

Токен для входа:

```bash
kubectl -n kubernetes-dashboard create token default
```

## 5. Результаты (скриншоты)

### kubectl get nodes

![kubectl get nodes](images/kubectl-get-nodes.png)

### Kubernetes Dashboard

![dashboard](images/dashboard.png)

## Уничтожение стенда

```bash
cd terraform
terraform destroy
```

## Эталонное решение

https://github.com/netology-code/kuber-homeworks_1.1_reference_03.25