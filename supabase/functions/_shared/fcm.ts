import { SignJWT, importPKCS8 } from "npm:jose@5";

const sa = JSON.parse(Deno.env.get("FIREBASE_SERVICE_ACCOUNT")!);

async function accessToken(): Promise<string> {
    const key = await importPKCS8(sa.private_key, "RS256");
    const jwt = await new SignJWT({ scope: "https://www.googleapis.com/auth/firebase.messaging" })
        .setProtectedHeader({ alg: "RS256" })
        .setIssuer(sa.client_email).setSubject(sa.client_email)
        .setAudience("https://oauth2.googleapis.com/token")
        .setIssuedAt().setExpirationTime("1h").sign(key);
    const r = await fetch("https://oauth2.googleapis.com/token", {
        method: "POST",
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        body: new URLSearchParams({
            grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion: jwt,
        }),
    });
    return (await r.json()).access_token;
}

export async function sendPush(token: string, title: string, body: string) {
    const at = await accessToken();
    await fetch(`https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`, {
        method: "POST",
        headers: { Authorization: `Bearer ${at}`, "Content-Type": "application/json" },
        body: JSON.stringify({ message: { token, notification: { title, body } } }),
    });
}