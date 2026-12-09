-- MURO DI GHIACCIO (stella G, costruzione): davanti a te sale scricchiolando un muro di ghiaccio
-- lucido ("CRRRK!") e ti ripara. Nel ghiaccio compare il RIFLESSO del nemico, una sagoma azzurra che lo
-- guarda e lo imita ("CHI E' QUELLO?"). Poi il riflesso esce dal muro e gli scivola incontro (cerchio
-- d'avviso sotto il nemico): "ABBRACCIO GELIDO!", lo stringe, lo congela per un attimo e va in frantumi.
-- Il muro resta qualche secondo a farti da riparo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local FROST = Color3.fromRGB(240, 250, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local c = G.fxColor(item.fx, item.colors[1] or ICE)
			local face = dir or S.dir(u)
			local e0 = S.enemy(u, 50)
			if e0 then
				face = G.flatDir(G.pos(u), G.pos(e0))
			end
			local base = S.ground(G.pos(u) + face * 5)
			local W, H = 9 * sz, 7 * sz
			local cfW = S.face(base, face)
			local wall = S.part({ size = Vector3.new(W, H, 1.4), color = c, mat = "Glass", transp = 0.3, solid = true, life = 6 })
			local rim = S.part({ size = Vector3.new(W + 0.6, 0.6, 1.8), color = FROST, mat = "Ice", life = 6 })
			S.fx("uproot", { pos = base, r = 4 })
			S.say(base + UP * (H + 1), "CRRRK!", FROST, 0.7)
			S.anim(0.45, function(a)
				local h = H * S.ease.back(a)
				wall.CFrame = cfW * CFrame.new(0, h / 2 - H / 2 + h * 0 + (h - H) * 0.5 + H / 2, 0)
				rim.CFrame = cfW * CFrame.new(0, h, 0)
			end)
			-- il riflesso: corpo, testa, braccia (sagoma azzurra dentro il muro)
			local fig = {
				S.part({ size = Vector3.new(1.8, 2.4, 0.8), color = FROST, transp = 0.4, mat = "Glass", life = 3 }),
				S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = FROST, transp = 0.4, mat = "Glass", life = 3 }),
				S.part({ size = Vector3.new(0.6, 2, 0.6), color = FROST, transp = 0.4, mat = "Glass", life = 3 }),
				S.part({ size = Vector3.new(0.6, 2, 0.6), color = FROST, transp = 0.4, mat = "Glass", life = 3 }),
			}
			local fpos, hug = base + UP * 0.1, 0
			local function pose(t)
				if not fig[1].Parent then
					return
				end
				local cf = S.face(fpos + UP * 2.4, face)
				local arm = math.rad(-90) * hug + math.sin(t * 8) * 0.15 * (1 - hug)
				fig[1].CFrame = cf
				fig[2].CFrame = cf * CFrame.new(0, 2, 0)
				fig[3].CFrame = cf * CFrame.new(-1.2, 1, 0) * CFrame.Angles(arm, 0, 0) * CFrame.new(0, -1, 0)
				fig[4].CFrame = cf * CFrame.new(1.2, 1, 0) * CFrame.Angles(arm, 0, 0) * CFrame.new(0, -1, 0)
			end
			S.loop(function(dt, t)
				pose(t)
				return fig[1].Parent ~= nil and S.alive(rec)
			end, 3)
			S.seq({
				{ 0.55, function()
					S.show("bubble", fpos + UP * 5, { tx = "CHI E' QUELLO?", c = c })
					S.show("sparkle", wall, { c = FROST, n = 8 })
				end },
				{ 1.0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local P = S.ground(e and G.pos(e) or (base + face * 10))
					S.warn(P, 4.5, 0.8, c)
					local from = fpos
					local goal = P - G.flatDir(from, P) * 1.2
					S.anim(0.8, function(a)
						fpos = from:Lerp(goal, S.ease.inOut(a))
						hug = math.max(0, (a - 0.6) / 0.4)
						if math.random() < 0.3 then
							S.fx("drop", { pos = fpos, c = FROST })
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "ABBRACCIO GELIDO!", c = c, size = 1.1 })
						S.fx("nova", { c = c, pos = P, r = 4.5 })
						S.show("props", P + UP * 2, { c = FROST, n = 10, mode = "wedge" })
						local _, list = S.hit(u, P, 4.5, 11 * k, { knock = 15, freeze = 1.2, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.show("bubble", list[j].u, { tx = "BRRR!", c = FROST })
						end
						for i = 1, #fig do
							S.remove(fig[i])
						end
					end)
				end },
				{ 5.2, function()
					S.fade(wall, 0.7)
					S.fade(rim, 0.7)
				end },
			})
		end,
	}
end
