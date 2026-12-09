-- CHITARRA (stella D, arma): le tre note normali restano. Al primo colpo e poi ogni quarto parte la
-- SERENATA: sul punto mirato si accende un cerchio di note che girano ("LA LA LAAA") e chi ci sta dentro
-- resta incantato, con i cuoricini sopra la testa. All'ultimo accordo una corda si spezza: "TWANG!",
-- schiocca come una frusta fino a ogni incantato (il suo cerchio lampeggia prima) e lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 130, 70)
	local NOTE = Color3.fromRGB(255, 220, 120)
	local HEART = Color3.fromRGB(255, 100, 150)
	local STRING = Color3.fromRGB(230, 230, 240)

	local function near(o, p, r)
		local q = G.pos(o)
		return Vector3.new(q.X - p.X, 0, q.Z - p.Z).Magnitude <= r + (o.radius or 1)
	end

	local function serenade(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, NOTE)
		local r = 9 * math.clamp(item.size or 1, 0.8, 1.6)
		local center = S.ground(S.aim(u, ps.aim, 40))
		item.ready = math.max(item.ready or 0, G.now() + 2.6)
		S.say(u.model, "UNA SERENATA...", WOOD, 1)
		S.warn(center, r, 0.7, HEART)
		-- sei note che girano sopra il cerchio
		local notes = {}
		for i = 1, 6 do
			notes[i] = S.part({ size = Vector3.new(0.7, 0.7, 0.7), shape = "Ball", color = c, neon = true, life = 3 })
		end
		S.anim(2.6, function(a)
			for i = 1, 6 do
				local ang = i * math.pi / 3 + a * 8
				local p = center + Vector3.new(math.cos(ang) * r * 0.8, 3 + math.sin(a * 20 + i) * 0.6, math.sin(ang) * r * 0.8)
				if notes[i].Parent then
					notes[i].CFrame = CFrame.new(p)
				end
			end
		end, function()
			for i = 1, 6 do
				S.remove(notes[i])
			end
		end)
		local fans = {}
		local spots = {}
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.show("label", center + UP * 6, { tx = "LA LA LAAA", c = c })
				local list = S.targets(u.team, center, r)
				for i = 1, math.min(#list, 4) do
					local o = list[i].u
					fans[#fans + 1] = o
					S.status(o, "charm", 2, 1, u)
					S.hitOne(u, o, 3 * k, { knock = 0, bag = w })
					S.show("label", o, { tx = "<3 <3", c = HEART })
					S.show("sparkle", G.pos(o) + UP * 3, { c = HEART, n = 6 })
				end
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.say(u.model, "ULTIMO ACCORDO!", WOOD, 0.9)
				for i = 1, #fans do
					local o = fans[i]
					if o.alive then
						spots[i] = S.ground(G.pos(o))
						S.warn(spots[i], 3.5, 0.7, STRING)
					end
				end
			end },
			{ 2.3, function()
				if not (u.alive and u.root) then
					return
				end
				local from = u.root.Position + UP * 0.5
				S.show("label", from + UP * 4, { tx = "TWANG!", c = STRING })
				S.shake(from, 0.6)
				for i = 1, #fans do
					local o = fans[i]
					local at = spots[i]
					if at and o.alive then
						-- la corda schiocca a zig-zag fino al cerchio
						local mid = (from + at) / 2 + UP * 3 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 4
						S.fx("line", { from = from, to = mid, c = STRING, w = 0.3 })
						S.fx("line", { from = mid, to = at + UP * 2, c = STRING, w = 0.3 })
						if near(o, at, 3.5) then
							S.hitOne(u, o, 8 * k, { knock = 45, fx = item.fx, bag = w })
						end
					end
				end
			end },
		})
	end

	return {
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			serenade(ps, item, w)
		end,
	}
end
