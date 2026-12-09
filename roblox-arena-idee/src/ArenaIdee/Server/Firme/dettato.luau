-- DETTATO (stella K, beam): la voce che detta e stordisce resta. Al primo colpo e poi ogni tre la voce detta
-- una parola difficile: "HO... CON L'ACCA!". Da terra salta fuori una grande lettera H blu che, siccome e'
-- MUTA, non fa nessun rumore: cammina in punta di piedi sulle sue due gambe fino al nemico, "SSST...", mentre
-- il cerchio avvisa. Arrivata li' fa un balzo e gli piomba addosso coi due piedi: "L'ACCA E' MUTA... MA PESA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 70, 190)
	local PAPER = Color3.fromRGB(245, 240, 225)

	local function acca(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.detBusy = G.now() + 3
		local k = S.mul(item)
		local cH = item.colors[1] or BLUE
		local cP = item.colors[2] or PAPER
		local c = G.fxColor(item.fx, cH)
		S.say(u.model, "HO... CON L'ACCA!", cH, 0.8)
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local sd = Vector3.new(-d.Z, 0, d.X)
			local L = 2.7
			local legs = {
				S.part({ size = Vector3.new(0.9, 4.2, 0.9), color = cH, life = L }),
				S.part({ size = Vector3.new(0.9, 4.2, 0.9), color = cH, life = L }),
			}
			local bar = S.part({ size = Vector3.new(2.2, 0.8, 0.8), color = cH, life = L })
			local shoes = {
				S.part({ size = Vector3.new(1, 0.35, 1.4), color = cP, life = L }),
				S.part({ size = Vector3.new(1, 0.35, 1.4), color = cP, life = L }),
			}
			-- pos = punto a terra, y = altezza del salto, step = passo in punta di piedi (0 = fermo)
			local st = { pos = S.ground(P - d * 9), y = -4.4, step = 0 }
			S.loop(function(dt, t)
				if not bar.Parent then
					return false
				end
				local base = CFrame.lookAt(st.pos, st.pos - d) * CFrame.new(0, st.y, 0)
				for i = 1, 2 do
					local sg = (i == 1) and -1 or 1
					local lift = st.step * math.max(0, math.sin(t * 14 + i * math.pi)) * 0.7
					local lp = base * CFrame.new(sg * 1.55, 2.5 + lift, 0)
					legs[i].CFrame = lp
					shoes[i].CFrame = lp * CFrame.new(0, -2.2, -0.2)
				end
				bar.CFrame = base * CFrame.new(0, 2.7 + st.step * 0.15 * math.sin(t * 28), 0)
				return u.alive
			end, L)
			S.anim(0.25, function(a)
				st.y = -4.4 * (1 - S.ease.back(a))
			end)
			S.seq({
				{ 0.25, function()
					S.warn(P, 3.6, 1.35, c)
					S.show("glyphs", st.pos + UP * 5, { tx = "...", c = cH, n = 3 })
					S.say(bar, "SSST...", cP, 0.9)
					st.step = 1
					local from = st.pos
					local to = S.ground(P - d * 1.2)
					S.anim(1.05, function(a)
						st.pos = from:Lerp(to, a)
					end)
				end },
				{ 1.3, function()
					st.step = 0
					local from = st.pos
					S.anim(0.3, function(a)
						st.pos = from:Lerp(P, a)
						st.y = 5 * S.ease.out(a)
					end)
				end },
				{ 1.65, function()
					S.anim(0.1, function(a)
						st.y = 5 * (1 - a)
					end)
				end },
				{ 1.75, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "L'ACCA E' MUTA... MA PESA!", c = c, size = 1.1 })
					S.shake(P, 0.5)
					S.fx("thud", { pos = P, r = 3.5 })
					S.hit(u, P, 3.6, 10 * k, { knock = 8, up = 6, stun = 0.6, fx = item.fx, bag = w })
				end },
				{ 2.2, function()
					local p0 = st.pos
					S.anim(0.4, function(a)
						st.y = -4.4 * a
					end)
					S.say(p0 + UP * 5, "...", cH, 0.4)
				end },
			})
		end, "dettato")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.detBusy or 0) then
				return
			end
			acca(ps, item, w)
		end,
	}
end
