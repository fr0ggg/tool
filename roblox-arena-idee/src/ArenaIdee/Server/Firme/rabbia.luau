-- RABBIA (stella D, potere): il doppio danno normale resta. In piu' diventi rosso fuoco e piu' grosso,
-- dalle orecchie escono sbuffi di fumo come una pentola che bolle "GRRR!". Sopra la testa si riempie la
-- barra della PRESSIONE; quando e' piena, per terra si accende un cerchio rosso (l'avviso) e scoppi in
-- uno sfogo "BASTAAA!" che spinge via tutti. Poi ti sgonfi e ti calmi: "...uff."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 50, 30)
	local CALM = Color3.fromRGB(140, 200, 255)

	local function rage(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root and u.model) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or RED)
		local char = u.model
		local base = char:GetAttribute("BaseScale") or 1
		local grow = 1.25 * math.clamp(item.size or 1, 1, 1.3)
		pcall(function()
			char:ScaleTo(base * grow)
		end)
		S.show("tint", u, { c = c, dur = 4.6 })
		S.show("bubble", u, { tx = "GRRR!", c = c })
		-- sbuffi dalle orecchie, sempre piu' fitti
		local puffs = 0
		local nextPuff = 0
		S.loop(function(dt, t)
			if not (u.alive and u.root) then
				return false
			end
			if t >= nextPuff then
				nextPuff = t + math.max(0.18, 0.5 - t * 0.08)
				puffs = puffs + 1
				local cf = u.root.CFrame
				local s = (puffs % 2 == 0) and 1 or -1
				local p0 = cf.Position + UP * 2.2 * grow + cf.RightVector * s * 0.8 * grow
				local puff = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), cf = CFrame.new(p0), color = Color3.fromRGB(235, 235, 235), transp = 0.2, life = 0.7 })
				S.anim(0.6, function(a)
					if puff.Parent then
						local z = 0.6 + a * 1.4
						puff.Size = Vector3.new(z, z, z)
						puff.CFrame = CFrame.new(p0 + UP * a * 2.5 + cf.RightVector * s * a * 1.2)
						puff.Transparency = 0.2 + a * 0.8
					end
				end)
			end
			return t < 4.4
		end, 4.6)
		S.seq({
			{ 2.2, function()
				if u.alive then
					S.show("meter", u, { tx = "PRESSIONE", c = c, dur = 1.6 })
					S.say(u.model, "GRRRRR!!", c, 1)
				end
			end },
			{ 3.6, function()
				if u.alive then
					S.warn(S.ground(G.pos(u)), 11, 0.8, c)
					S.show("shake", u, { r = 14, size = 0.4 })
				end
			end },
			-- lo sfogo
			{ 4.4, function()
				if not (u.alive and u.root) then
					return
				end
				local p = S.ground(G.pos(u))
				S.show("label", p + UP * 7, { tx = "BASTAAA!", c = c })
				S.fx("nova", { pos = p, r = 11, c = c })
				S.show("ring", p, { c = c, r = 11, n = 2 })
				S.show("smoke", p + UP * 2, { c = Color3.fromRGB(240, 240, 240), n = 8 })
				S.hit(u, p, 11, 9 * k, { knock = 85, up = 30, fx = item.fx, bag = bag })
			end },
			-- si calma
			{ 4.9, function()
				if char.Parent then
					pcall(function()
						char:ScaleTo(base)
					end)
				end
				if u.alive then
					S.say(u.model, "...uff.", CALM, 1.2)
					S.show("sparkle", u, { c = CALM, n = 6 })
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rage(ps, item)
		end,
	}
end
