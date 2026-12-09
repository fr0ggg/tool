-- HEAVY METAL (stella P, strike): l'accordo sparato a cono dall'ampli resta. In piu' il riff e' cosi'
-- PESANTE che le sue note sono di ghisa vera: tre grosse NOTE di ferro nero cadono dal cielo sul nemico una
-- dopo l'altra, "DONK!", "DENK!", "DUNK!", sempre piu' basse (ogni volta il cerchio avvisa). Per finire la
-- CROMA DOPPIA, due note legate dalla sbarra, "UNA TONNELLATA!", gli piomba a cavallo: "SBAAANG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(45, 45, 52)
	local SILVER = Color3.fromRGB(190, 195, 205)
	local WORDS = { "DONK!", "DENK!", "DUNK!" }

	-- una nota di ferro: testa schiacciata, gambo e bandierina
	local function note(cI, life, s)
		local head = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.7, 1.7) * s, color = cI, mat = "Metal", life = life })
		local stem = S.part({ size = Vector3.new(0.35, 4.2, 0.35) * s, color = cI, mat = "Metal", life = life })
		local flag = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.8, 1.2) * s, color = cI, mat = "Metal", life = life })
		return function(pos, tilt)
			local cf = CFrame.new(pos) * CFrame.Angles(0, 0, tilt or 0)
			head.CFrame = cf * CFrame.Angles(0, 0, 0.35)
			stem.CFrame = cf * CFrame.new(1 * s, 2 * s, 0)
			flag.CFrame = cf * CFrame.new(1.4 * s, 3.4 * s, 0) * CFrame.Angles(0, math.pi / 2, 0)
		end, { head, stem, flag }
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or IRON
			local cS = item.colors[2] or SILVER
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 60))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				S.say(u.model, "TROPPO PESANTE!", cS, 0.7)
				-- tre note che cadono una dopo l'altra, sempre sul nemico
				for i = 1, 3 do
					G.after((i - 1) * 0.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground((e and e.alive) and G.pos(e) or P)
						P = Q
						S.warn(Q, 3, 0.6, c)
						local set, parts = note(cI, 2, 1)
						S.anim(0.6, function(a)
							set(Q + UP * (1 + 20 * (1 - a * a)), 0.4 * (1 - a))
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Q + UP * 6, { tx = WORDS[i], c = cS, size = 0.8 + i * 0.15 })
							S.fx("thud", { pos = Q, r = 3 })
							S.show("props", Q + UP, { mode = "cube", c = cI, c2 = cS, n = 4, size = 0.4 })
							S.hit(u, Q, 3, 5 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = rec })
							S.anim(0.25, function(a)
								set(Q + UP * (1 + 1.5 * 4 * a * (1 - a)), 0.3 * a)
							end)
							for j = 1, #parts do
								S.fade(parts[j], 0.6)
							end
						end)
					end, "nota di ghisa")
				end
				-- la croma doppia da una tonnellata
				G.after(1.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local Q = S.ground((e and e.alive) and G.pos(e) or P)
					S.warn(Q, 5, 0.8, c)
					S.say(Q + UP * 12, "UNA TONNELLATA!", c, 0.8)
					local s = 1.5
					local setA, pa = note(cI, 2.2, s)
					local setB, pb = note(cI, 2.2, s)
					local beam = S.part({ size = Vector3.new(4.6, 0.7, 0.7), color = cS, mat = "Metal", life = 2.2 })
					S.anim(0.8, function(a)
						local y = 1.3 + 24 * (1 - a * a)
						setA(Q + Vector3.new(-2.6, y, 0), 0)
						setB(Q + Vector3.new(2.6, y, 0), 0)
						beam.CFrame = CFrame.new(Q + Vector3.new(-1.1, y + 5.6, 0))
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 9, { tx = "SBAAANG!", c = c, size = 1.5 })
						S.fx("quake", { pos = Q, r = 5 })
						S.show("ring", Q, { c = cS, r = 9 })
						S.shake(Q, 1.2)
						local _, list = S.hit(u, Q, 5, 11 * k, { knock = 16, up = 10, stun = 0.6, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.show("glyphs", list[j].u, { tx = "*", c = cS, n = 5, mode = "orbit" })
						end
						G.after(0.7, function()
							for j = 1, 3 do
								S.fade(pa[j], 0.5)
								S.fade(pb[j], 0.5)
							end
							S.fade(beam, 0.5)
						end, "croma via")
					end)
				end, "croma doppia")
			end, "heavy metal")
		end,
	}
end
