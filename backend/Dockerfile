FROM node:18-alpine

WORKDIR /app

# Copia package.json e instala dependências
COPY package*.json ./
RUN npm install --production

# Copia código fonte
COPY . .

# Expõe a porta 80
EXPOSE 80

# Comando de inicialização
CMD ["node", "server.js"]
