-- CRINGE (stella D, potere aura): dopo l'aura normale si accende un occhio di bue su di te e accanto
-- spuntano un tamburo e un piatto. Racconti una barzelletta TERRIBILE (fumetto lettera per lettera)
-- mentre un anello a terra avvisa chi e' vicino. Battuta finale: "TU-DUM-TSS!" (il piatto vibra),
-- poi silenzio imbarazzato: "CRI... CRI...", un cespuglio secco rotola davanti a tutti e i nemici
-- nell'anello diventano verdognoli, si coprono gli occhi ("///") e restano bloccati dalla vergogna.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local GREEN = Color3.fromRGB(150, 200, 90)
	local BRUSH = Color3.fromRGB(170, 140, 90)
	local JOKES = {
		"PERCHE' IL LIBRO DI MATEMATICA E' TRISTE? HA TROPPI PROBLEMI!",
		"COSA FA UNA MUCCA IN PALESTRA? IL LATTE... MUSCOLARE!",
		"SAI COME SI CHIAMA UN DINOSAURO CHE DORME? DINO-RONFO!",
	}

	return {
		route = "power",
		onUse = function(ps, item)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local bag = { item = item }
			local c = item.colors[1] or PINK
			local R = 14 * math.clamp(item.size or 1, 0.8, 1.5)
			local me = G.pos(u)
			local fwd = S.dir(u)
			local side = Vector3.new(-fwd.Z, 0, fwd.X)
			-- tamburo e piatto della batteria accanto a te
			local gp = S.ground(me + side * 3)
			local drum = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2, 2), color = Color3.fromRGB(200, 40, 50), cf = CFrame.new(gp + UP * 0.7) * CFrame.Angles(0, 0, math.pi / 2), life = 3.6 })
			local stand = S.part({ size = Vector3.new(0.15, 3, 0.15), color = Color3.fromRGB(160, 160, 170), cf = CFrame.new(gp + side * 1.4 + UP * 1.5), mat = "Metal", life = 3.6 })
			local cym = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2, 2), color = Color3.fromRGB(230, 190, 70), mat = "Metal", cf = CFrame.new(gp + side * 1.4 + UP * 3) * CFrame.Angles(0, 0, math.pi / 2), life = 3.6 })
			S.show("spot", u, { c = c, dur = 2.4 })
			S.show("bubble", u, { tx = JOKES[math.random(1, #JOKES)], c = c, dur = 2 })
			S.warn(S.ground(me), R, 1.6, GREEN)
			S.seq({
				{ 1.6, function()
					if not (u.alive and cym.Parent) then
						return
					end
					S.show("label", gp + UP * 4.5, { tx = "TU-DUM-TSS!", c = Color3.fromRGB(255, 230, 120) })
					local cf0 = cym.CFrame
					S.anim(0.6, function(a)
						if cym.Parent then
							cym.CFrame = cf0 * CFrame.Angles(math.sin(a * 40) * 0.3 * (1 - a), 0, 0)
						end
					end)
					drum.Size = Vector3.new(1.2, 2.2, 2.2)
					local _, list = S.hit(u, S.ground(me), R, 7 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = bag })
					for j = 1, #(list or {}) do
						local t = list[j].u
						S.show("tint", t, { c = GREEN, dur = 2.2 })
						S.show("glyphs", t, { tx = "///", c = GREEN, n = 4 })
						S.say(t.model, (j % 2 == 1) and "CHE IMBARAZZO..." or "NON GUARDO!", GREEN, 1.4)
					end
				end },
				{ 2.2, function()
					if not u.alive then
						return
					end
					S.show("label", me + UP * 6, { tx = "CRI... CRI...", c = Color3.fromRGB(200, 200, 200) })
					-- il cespuglio secco rotola davanti a tutti nel silenzio
					local a0 = S.ground(me + fwd * 8 - side * 12) + UP * 1
					local b0 = S.ground(me + fwd * 8 + side * 12) + UP * 1
					local weed = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = BRUSH, mat = "Grass", transp = 0.25, life = 2 })
					S.anim(1.6, function(a)
						if weed.Parent then
							weed.CFrame = CFrame.new(a0:Lerp(b0, a) + UP * math.abs(math.sin(a * 12)) * 0.8) * CFrame.Angles(0, 0, -a * 14)
						end
					end, function()
						S.remove(weed)
					end)
					-- chi e' ancora nell'anello si sente peggio: rallentato
					local list = S.targets(u.team, S.ground(me), R)
					for j = 1, #list do
						S.status(list[j].u, "slow", 1.5, 0.5, u)
					end
				end },
				{ 3.3, function()
					S.fade(drum, 0.3)
					S.fade(stand, 0.3)
					S.fade(cym, 0.3)
				end },
			})
		end,
	}
end
