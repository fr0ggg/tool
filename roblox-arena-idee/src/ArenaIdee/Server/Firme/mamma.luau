-- MAMMA (stella C, potere): l'abbraccio normale resta (aura che cura). In piu' sopra di te compare
-- un dito gigante che fa "NO NO" e la mamma chiama a tutto volume: "VIENI QUI SUBITO!" (cerchio rosa
-- che si allarga = avviso). Chi e' dentro resta impietrito (punto esclamativo). Poi il dito punta un
-- angolo dell'arena: li' spuntano due pareti e uno sgabello, e i nemici volano "IN CASTIGO!" nell'angolo,
-- dove restano rallentati a riflettere finche' l'angolo sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 170)
	local WALL = Color3.fromRGB(240, 225, 200)

	local function scold(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local r = 13 * math.clamp(item.size or 1, 0.8, 1.6)
		local p0 = G.pos(u)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)

		-- 1) il dito gigante sopra la testa che fa "no no"
		local finger = S.prop("glove", "finger", { Color3.fromRGB(255, 205, 170), c }, 3)
		local fh = S.anim(4.2, function(a)
			if finger.Parent and u.alive and u.root then
				local wag = math.sin(a * 30) * 0.5 * (a < 0.35 and 1 or 0)
				S.place(finger, CFrame.new(G.pos(u) + UP * 5.5) * CFrame.Angles(0, math.atan2(-dir.X, -dir.Z), wag))
			end
		end, function()
			if finger.Parent then
				S.fade(finger, 0.3)
			end
		end)
		S.show("bubble", u, { tx = "VIENI QUI SUBITO!", c = PINK })
		S.warn(S.ground(p0), r, 0.8, c)
		S.show("ring", S.ground(p0), { c = c, r = r, n = 3 })

		-- 2) chi e' dentro si impietrisce
		local caught = {}
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.shake(G.pos(u), 1.5)
				local list = G.targets(u.team, G.pos(u), r)
				for i = 1, math.min(#list, 4) do
					local o = list[i].u
					caught[#caught + 1] = o
					S.say(G.pos(o) + UP * 3, "!", Color3.fromRGB(255, 240, 80), 1)
					S.status(o, "stun", 1, 1, u)
					S.hitOne(u, o, 5 * k, { knock = 0, bag = bag })
				end
			end },
			-- 3) l'angolo del castigo e il volo
			{ 1.5, function()
				if not u.alive then
					return
				end
				local corner = S.ground(G.pos(u) + side * 16 + dir * 10)
				local face = G.flatDir(corner, G.pos(u))
				local fs = Vector3.new(-face.Z, 0, face.X)
				local parts = {
					S.part({ size = Vector3.new(0.5, 5, 5), cf = S.face(corner - face * 2.5 + fs * 0 + UP * 2.5, face) * CFrame.new(-2.5, 0, 0), color = WALL, life = 4.5 }),
					S.part({ size = Vector3.new(5, 5, 0.5), cf = S.face(corner + UP * 2.5, face) * CFrame.new(0, 0, 2.5), color = WALL, life = 4.5 }),
				}
				local stool = S.prop("chair", "stool", { Color3.fromRGB(160, 110, 70) }, 2)
				S.place(stool, S.face(corner, face))
				S.remove(stool, 4.5)
				S.fx("build", { pos = corner, r = 4, c = WALL })
				S.say(corner + UP * 6, "IN CASTIGO!", PINK, 1.6)
				S.warn(corner, 3, 0.6, c)
				for i = 1, #caught do
					local o = caught[i]
					if o.alive then
						local d = corner - G.pos(o)
						G.knock(o, Vector3.new(d.X, 0, d.Z) * 2.2 + UP * 35)
					end
				end
				-- chi atterra nell'angolo resta a riflettere (rallentato)
				S.seq({
					{ 0.7, function()
						S.fx("poof", { pos = corner, r = 4, c = PINK })
						local n = S.hit(u, corner, 5, 7 * k, { knock = 5, slow = 2.5, bag = bag })
						if n > 0 then
							S.show("label", corner + UP * 4, { tx = "PENSACI!", c = PINK })
						end
					end },
					{ 3.6, function()
						for i = 1, #parts do
							if parts[i].Parent then
								S.fade(parts[i], 0.4)
							end
						end
						if stool.Parent then
							S.fade(stool, 0.4)
						end
					end },
				})
			end },
		})
		return fh
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			scold(ps, item)
		end,
	}
end
