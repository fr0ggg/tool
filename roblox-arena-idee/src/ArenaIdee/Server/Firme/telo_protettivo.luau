-- TELO PROTETTIVO (stella Q, throw): i teli che coprono e accecano partono come sempre. In piu' sopra il
-- nemico scende planando un TELO di plastica gigante che ondeggia come una medusa (il cerchio e'
-- l'avviso): "COPRIAMO TUTTO!". Lo impacchetta come un mobile prima di imbiancare, due giri di nastro di
-- carta, "STRAP! STRAP!". Arriva la secchiata di bianco, "SPLASH!"... "MENO MALE C'ERA IL TELO!". Poi il
-- telo si strappa di colpo, "STRAPPP!", e lui schizza fuori tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLEAR = Color3.fromRGB(235, 240, 245)
	local TAPE = Color3.fromRGB(235, 215, 150)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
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
				local cS = item.colors[1] or CLEAR
				local cP = item.colors[2] or Color3.new(1, 1, 1)
				local c = G.fxColor(item.fx, Color3.fromRGB(120, 130, 160))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.8
				-- il telo piatto che plana, poi il "mobile coperto" (fagotto) con i due giri di nastro
				local sheet = S.part({ size = Vector3.new(9, 0.15, 9), color = cS, mat = "Glass", transp = 0.35, life = L })
				local bundle = S.part({ size = Vector3.new(4.6, 6.6, 4.6), color = cS, mat = "Glass", transp = 1, life = L })
				local top = S.part({ shape = "Ball", size = Vector3.new(4.8, 2.4, 4.8), color = cS, mat = "Glass", transp = 1, life = L })
				local tapes = {}
				for i = 1, 2 do
					tapes[i] = S.part({ size = Vector3.new(4.9, 0.5, 4.9), color = TAPE, mat = "Fabric", transp = 1, life = L })
				end
				local base = S.face(P, d)
				S.say(P + UP * 13, "COPRIAMO TUTTO!", cS, 0.8)
				S.warn(P, 4, 0.9, c)
				S.anim(0.9, function(a)
					local y = 14 * (1 - a)
					local wob = math.sin(a * 14) * (1 - a)
					sheet.CFrame = base * CFrame.new(math.sin(a * 7) * 1.5, y + 3.3, 0) * CFrame.Angles(wob * 0.3, 0, wob * 0.25)
					sheet.Size = Vector3.new(9 - a * 2 + math.sin(a * 14) * 0.6, 0.15, 9 - a * 2)
				end, function()
					sheet.Transparency = 1
					bundle.Transparency = 0.3
					top.Transparency = 0.3
					bundle.CFrame = base + UP * 3.3
					top.CFrame = base + UP * 6.6
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "COPERTO!", c = cS, size = 1 })
					S.hit(u, P, 4, 4 * k, { knock = 0, stun = 1.4, slow = 2, fx = item.fx, bag = rec })
				end)
				S.seq({
					{ 1.25, function()
						tapes[1].Transparency = 0
						tapes[1].CFrame = base + UP * 2
						S.show("label", P + UP * 7, { tx = "STRAP!", c = TAPE, size = 0.8 })
					end },
					{ 1.5, function()
						tapes[2].Transparency = 0
						tapes[2].CFrame = base + UP * 4.6
						S.show("label", P + UP * 8, { tx = "STRAP!", c = TAPE, size = 0.9 })
						S.warn(P, 4.5, 1.05, c)
					end },
					{ 1.65, function()
						-- la secchiata di bianco finisce tutta sul telo
						local blob = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = cP, mat = "Glass", life = 0.8 })
						S.fly(blob, P - d * 6 + UP * 9, P + UP * 7.5, 0.35, 3, function()
							S.remove(blob)
							bundle.Color = cP
							top.Color = cP
							bundle.Transparency = 0.05
							top.Transparency = 0.05
							S.show("props", P + UP * 7, { mode = "ball", c = cP, n = 8, size = 0.5 })
							S.show("label", P + UP * 9, { tx = "SPLASH!", c = cP, size = 1 })
							S.say(u.model, "MENO MALE C'ERA IL TELO!", cP, 0.9)
						end)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local side = Vector3.new(-d.Z, 0, d.X)
						for _, p in ipairs({ bundle, top, tapes[1], tapes[2] }) do
							local s = (p == bundle or p == tapes[1]) and 1 or -1
							S.fly(p, p.Position, p.Position + side * (6 * s) + UP * 2, 0.4, 3, function()
								S.fade(p, 0.3)
							end, 2)
						end
						S.show("label", P + UP * 7, { tx = "STRAPPP!", c = c, size = 1.3 })
						S.show("confetti", P + UP * 3, { c = cS, c2 = TAPE, n = 12 })
						local _, list = S.hit(u, P, 4.5, 8 * k, { knock = 18, up = 14, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.4)
						end
					end },
				})
			end, "telo_protettivo")
		end,
	}
end
