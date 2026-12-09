-- ARCHIBUGIO A TROMBA (stella J, shoot): il ventaglio di monete resta. Al primo colpo e poi ogni quattro
-- "CARICA TUTTO!": la bocca a tromba si allarga, ci finisce dentro di tutto e "BADABUM!" spara le
-- CIANFRUSAGLIE della stiva: uno stivale, una padella, un pesce e per ultima l'ancora. Volano ad arco
-- una dopo l'altra e dove cadranno si accende un cerchio. Ognuna fa il suo verso: "STOMP!", "DONG!",
-- "SCIAF!"... e l'ancora "CLANG!" schiaccia e fa saltare chi c'e' sotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRONZE = Color3.fromRGB(190, 135, 60)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local JUNK = {
		{ "shoe", "boot", { Color3.fromRGB(90, 55, 30) }, 1.8, "STOMP!", 4 },
		{ "pan", "pan", { Color3.fromRGB(60, 60, 65) }, 1.8, "DONG!", 4 },
		{ "fish", "fish", { Color3.fromRGB(120, 170, 200), Color3.fromRGB(230, 230, 240) }, 2, "SCIAF!", 4 },
		{ "hook", "anchor", { Color3.fromRGB(80, 85, 95) }, 2.8, "CLANG!", 8 },
	}

	local function volley(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or BRONZE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local spots = { P + side * 2.2, P - side * 2.2, P + d * 1.8, P }
		local mouth = (G.muzzle and G.muzzle(u)) or (u.root.Position + UP * 2)
		-- la bocca a tromba che si allarga
		local bell = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = c, mat = "Metal", life = 1.9 })
		S.anim(0.5, function(a)
			if not (bell.Parent and u.root) then
				return
			end
			local m = (G.muzzle and G.muzzle(u)) or (u.root.Position + UP * 2)
			local s = 1 + S.ease.back(a) * 2.6
			bell.Size = Vector3.new(0.3, s, s)
			bell.CFrame = CFrame.lookAt(m, m + d) * CFrame.Angles(0, math.pi / 2, 0)
		end)
		S.say(u.model, "CARICA TUTTO!", GOLD, 0.8)
		S.show("glyphs", mouth, { tx = "?", c = GOLD, n = 4 })
		local function fire(i)
			if not (u.alive and u.root) then
				return
			end
			local j = JUNK[i]
			local to = spots[i]
			local from = (G.muzzle and G.muzzle(u)) or (u.root.Position + UP * 2)
			local r = (i == 4) and 4 or 3
			S.warn(to, r, 0.8, c)
			S.fx("muzzle", { c = GOLD, pos = from })
			if i == 1 then
				S.show("label", from + UP * 3, { tx = "BADABUM!", c = GOLD, size = 1.2 })
				S.shake(from, 0.5)
			end
			local ok, m = pcall(S.prop, j[1], j[2], j[3], j[4])
			local obj = ok and m or S.part({ size = Vector3.new(1.4, 1.4, 1.4), color = j[3][1], life = 2 })
			S.remove(obj, 2.2)
			S.fly(obj, from, to + UP * 0.8, 0.8, 9 + i, function()
				if not u.alive then
					return
				end
				S.show("label", to + UP * 5, { tx = j[5], c = (i == 4) and c or GOLD, size = 0.8 + i * 0.12 })
				S.fx("thud", { pos = to, r = r })
				local last = i == 4
				S.hit(u, to, r, j[6] * k, { knock = last and 20 or 6, up = last and 16 or nil, stun = last and 0.5 or nil, fx = item.fx, bag = w })
				if last then
					S.shake(to, 0.7)
					S.show("confetti", to + UP * 2, { c = GOLD, n = 10 })
				end
				if obj.Parent then
					S.fade(obj, 0.6)
				end
			end, 1.5)
		end
		S.seq({
			{ 0.5, function() fire(1) end },
			{ 0.75, function() fire(2) end },
			{ 1.0, function() fire(3) end },
			{ 1.35, function() fire(4) end },
			{ 1.6, function()
				if bell.Parent then
					S.fade(bell, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.stivaT or -10) < 3 then
				return
			end
			w.stivaT = G.now()
			volley(ps, item, w)
		end,
	}
end
