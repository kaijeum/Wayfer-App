# Build stage
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy project file and restore dependencies first for better layer caching
COPY Wafer.csproj ./
RUN dotnet restore Wafer.csproj

# Copy the remaining source files and publish
COPY . ./
RUN dotnet publish Wafer.csproj -c Release -o /app/publish --no-restore

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app

ENV ASPNETCORE_ENVIRONMENT=Production
ENV DOTNET_RUNNING_IN_CONTAINER=true

COPY --from=build /app/publish .

EXPOSE 8080

# Render injects the PORT environment variable at runtime
ENTRYPOINT ["sh", "-c", "exec dotnet Wafer.dll --urls http://0.0.0.0:${PORT:-8080}"]
