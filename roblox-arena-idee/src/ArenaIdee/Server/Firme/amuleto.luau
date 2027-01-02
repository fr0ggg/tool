-- AMULETO (stella F, potere): l'armatura normale resta. In piu' la gemma ti si appende al collo e per
-- un secondo e mezzo fa da SALVADANAIO DEI COLPI: ogni danno che prendi la fa brillare e compare il numero.
-- Poi la gemma vola sopra il nemico piu' vicino, sotto di lui si accende un cerchio viola (l'avviso) e
-- gli scarica addosso tutto in un raggio: "RESTITUITO!" (un colpo base, piu' forte se ti hanno colpito).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(170, 80, 255)
	local GOLD = Color3.fromRGB(255, 205, 70)

	local function charm(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or VIOLET
		local gold = item.colors[2] or GOLD
		local fxc = G.fxColor(item.fx, c)
		local gem = S.part({ size = Vector3.new(0.9, 1.3, 0.9), color = c, mat = "Glass", neon = true, life = 3.6 })
		local chain = S.part({ size = Vector3.new(1.4, 0.12, 0.12), color = gold, mat = "Metal", life = 2.2 })
		local stored, mode = 0, "neck"
		S.say(u.model, "TIENI IL CONTO...", gold, 0.9)
		-- ogni danno subito mentre la gemma e' al collo finisce dentro
		local stopHurt = S.onHurt(u, function(d)
			if mode ~= "neck" or not gem.Parent then
				return
			end
			stored = stored + d
			S.show("label", gem.Position + UP * 2, { tx = "+" .. math.floor(d), c = c, size = 0.6 })
			gem.Size = Vector3.new(0.9, 1.3, 0.9) * (1 + math.min(1, stored / 40))
		end, 1.6)
		S.loop(function(dt, t)
			if not gem.Parent then
				return false
			end
			if mode == "neck" then
				if not (u.alive and u.root) then
					S.remove(gem)
					S.remove(chain)
					return false
				end
				local cf = u.root.CFrame * CFrame.new(0, 0.5, -0.8)
				gem.CFrame = cf * CFrame.Angles(0, t * 3, math.rad(45))
				chain.CFrame = cf * CFrame.new(0, 0.8, 0.2)
			end
			return t < 3.5
		end, 4)
		S.seq({
			{ 1.4, function()
				stopHurt()
				S.remove(chain)
				if not (u.alive and gem.Parent) then
					return
				end
				local e = S.enemy(u, 50)
				if not e then
					S.fade(gem, 0.4)
					return
				end
				mode = "fly"
				local spot = S.ground(G.pos(e))
				S.warn(spot, 4, 0.6, fxc)
				S.say(spot + UP * 9, "RESTITUITO...", c, 0.7)
				S.fly(gem, gem.Position, spot + UP * 9, 0.35, 2, nil, 2)
				G.after(0.6, function()
					if not (u.alive and gem.Parent) then
						return
					end
					local top = spot + UP * 9
					S.fx("bolt", { big = true, c = c, from = top, to = spot })
					S.fx("nova", { c = c, pos = spot, r = 4 })
					S.show("label", spot + UP * 5, { tx = "RESTITUITO!", c = gold, size = 1.2 })
					local extra = math.min(12, stored * 0.3)
					S.hit(u, spot, 4, (8 + extra) * k, { knock = 25, stun = 0.4, fx = item.fx, bag = bag })
					S.fx("pop", { c = c, pos = top, r = 2 })
					S.remove(gem)
				end, "amuleto raggio")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			charm(ps, item)
		end,
	}
end
