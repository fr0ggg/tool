-- AMMONITE (stella R, throw): il fossile a spirale che curva in volo e rimbalza resta. In piu' davanti a te
-- si pianta un'AMMONITE gigante che si SROTOLA come una lingua di carnevale: la spirale di pietra si
-- distende per terra fino al nemico, "SROTOLA!" (la corsia d'avviso), e la punta gli si arriccia attorno
-- alle caviglie: "ARRICCIA!". Poi "RIAVVOLGI!": la spirale si riarrotola di scatto e se lo tira dietro verso
-- di te. Alla fine il guscio si chiude, "CLAC!", e si rimette a dormire sotto terra: "ALTRI CENTO MILIONI
-- DI ANNI DI NANNA...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(200, 180, 145)
	local DARK = Color3.fromRGB(140, 120, 95)
	local NR = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[2] or SHELL
				local cD = item.colors[1] or DARK
				local c = G.fxColor(item.fx, cS)
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local R = 2.6
				local B = O + d * 3
				local D = math.max(6, (Vector3.new(P.X, 0, P.Z) - Vector3.new(B.X, 0, B.Z)).Magnitude + 1.5)
				local L = 3.6
				local face = CFrame.lookAt(Vector3.new(), d)
				local shell = S.part({ shape = "Cylinder", size = Vector3.new(1.4, R * 2, R * 2), color = cS, mat = "Limestone", life = L })
				local ring1 = S.part({ shape = "Cylinder", size = Vector3.new(1.55, R * 1.4, R * 1.4), color = cD, mat = "Limestone", life = L })
				local ring2 = S.part({ shape = "Cylinder", size = Vector3.new(1.7, R * 0.8, R * 0.8), color = cS, mat = "Limestone", life = L })
				local core = S.part({ shape = "Cylinder", size = Vector3.new(1.85, R * 0.3, R * 0.3), color = cD, mat = "Limestone", life = L })
				local strip = S.part({ size = Vector3.new(1.8, 0.35, 0.2), color = cS, mat = "Limestone", life = L })
				local ridges = {}
				for i = 1, NR do
					ridges[i] = S.part({ size = Vector3.new(2, 0.5, 0.3), color = cD, mat = "Limestone", transp = 1, life = L })
				end
				local curl = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.1, 0.1), color = cS, mat = "Limestone", transp = 1, life = L })
				local st = { len = 0, spin = 0, sink = 0, curl = 0 }
				S.loop(function()
					if not shell.Parent then
						return false
					end
					local C = B + UP * (R - st.sink)
					local base = CFrame.new(C) * face * CFrame.Angles(st.spin, 0, 0)
					shell.CFrame = base
					ring1.CFrame = base * CFrame.new(0, R * 0.25, 0)
					ring2.CFrame = base * CFrame.new(0, R * 0.45, R * 0.1)
					core.CFrame = base * CFrame.new(0, R * 0.55, R * 0.15)
					local len = math.max(0.2, D * st.len)
					strip.Size = Vector3.new(1.8, 0.35, len)
					strip.CFrame = S.face(B + d * (len / 2) + UP * 0.2, d)
					for i = 1, NR do
						local at = D * i / (NR + 1)
						ridges[i].Transparency = (at < len) and 0 or 1
						ridges[i].CFrame = S.face(B + d * at + UP * 0.35, d)
					end
					local cr = 4.2 * st.curl
					curl.Size = Vector3.new(1.2, math.max(0.1, cr), math.max(0.1, cr))
					curl.Transparency = (st.curl > 0.05) and 0.1 or 1
					curl.CFrame = CFrame.new(B + d * len + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2)
					return S.alive(rec)
				end, L)
				for i = 1, 3 do
					S.warn(B + d * (D * i / 3), 2.5, 1.0, c)
				end
				S.say(B + UP * (R * 2 + 1.5), "SROTOLA!", cS, 0.7)
				S.anim(0.6, function(a)
					st.len = S.ease.out(a)
					st.spin = -a * 8
				end)
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.line(u, B, B + d * D, 1.5, 5 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
						S.anim(0.25, function(a)
							st.curl = S.ease.back(a)
						end)
						S.say(P + UP * 4, "ARRICCIA!", cD, 0.6)
						S.warn(P, 4, 0.65, c)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", B + UP * (R * 2 + 2), { tx = "RIAVVOLGI!", c = cS, size = 1.1 })
						-- colpo con il centro oltre il nemico: la spinta lo porta verso di te
						S.hit(u, P + d * 2.5, 4, 7 * k, { knock = 30, up = 4, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							st.len = 1 - S.ease.inOut(a)
							st.spin = -8 + a * 10
							st.curl = 1 - a
						end)
					end },
					{ 1.9, function()
						S.show("label", B + UP * (R * 2 + 2), { tx = "CLAC!", c = cD, size = 1.2 })
						S.fx("pulse", { c = cS, pos = B + UP * R, r = 3 })
					end },
					{ 2.2, function()
						S.say(B + UP * (R * 2 + 1), "ALTRI CENTO MILIONI DI ANNI DI NANNA...", cS, 1.1)
						S.show("glyphs", B + UP * R, { tx = "z", c = cS, n = 3, mode = "rise" })
						S.anim(0.8, function(a)
							st.sink = R * 2.2 * a
						end)
					end },
				})
			end, "ammonite_fossile")
		end,
	}
end
