import { createRemoteJWKSet, jwtVerify } from "npm:jose@5";

const JWKS = createRemoteJWKSet(new URL(
    "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com"
));
const PROJECT_ID = Deno.env.get("FIREBASE_PROJECT_ID")!;

export async function requireUser(req: Request): Promise<string> {
    const token = req.headers.get("x-firebase-token");
    if (!token) throw new Response("Unauthorized", { status: 401 });
    try {
        const { payload } = await jwtVerify(token, JWKS, {
            issuer: `https://securetoken.google.com/${PROJECT_ID}`,
            audience: PROJECT_ID,
        });
        return payload.sub as string;
    } catch {
        throw new Response("Unauthorized", { status: 401 });
    }
}