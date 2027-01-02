-- GUANTONI (stella D, arma): i pugni normali restano. Al primo pugno e poi ogni 6 i guantoni si gonfiano
-- come palloncini ("PUFF!") e partono su braccia a molla: gancio sinistro ("PAF!"), gancio destro ("POF!")
-- e montante ("SU!") che manda il nemico per aria a girare tra le stelline. Mentre ricade si accende
-- un cerchio dorato: quando tocca terra suona la campanella "DING DING!" e resta stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 30, 40)
	local GOLD = Color3.fromRGB(255, 210, 60)

	local function pulse(t, t0)
		local d = math.abs(t - t0)
		if d > 0.12 then
			return 0
		end
		return 1 - d / 0.12
	end

	local function combo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or RED
		local c2 = item.colors[2] or Color3.new(1, 1, 1)
		local dir = S.dir(u, ps.aim)
		local e = G.nearestEnemy(u.team, G.pos(u) + dir * 8, 9)
		local spot = S.ground(e and G.pos(e) or (G.pos(u) + dir * 5))
		dir = G.flatDir(G.pos(u), spot)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		item.ready = math.max(item.ready or 0, G.now() + 2.6)

		local gl = S.prop("glove", "boxing", { c, c2 }, 1.2)
		local gr = S.prop("glove", "boxing", { c, c2 }, 1.2)
		S.grow(gl, 0.6, 1.8, 0.5)
		S.grow(gr, 0.6, 1.8, 0.5)
		S.say(u.model, "PUFF! UNO... DUE...", c, 0.6)
		S.warn(spot, 3.5, 0.6, c)
		S.anim(2.3, function(a)
			if not (u.alive and u.root and gl.Parent) then
				return
			end
			local t = a * 2.3
			local base = G.pos(u)
			local hit = spot + UP * 2.5
			local L = pulse(t, 0.6)
			local Rr = math.max(pulse(t, 0.85), pulse(t, 1.15))
			local restL = base + side * 1.8 + UP + dir * 1.2
			local restR = base - side * 1.8 + UP + dir * 1.2
			S.place(gl, S.face(restL:Lerp(hit, L), dir))
			S.place(gr, S.face(restR:Lerp(hit + UP * pulse(t, 1.15) * 2, Rr), dir))
		end, function()
			S.fade(gl, 0.3)
			S.fade(gr, 0.3)
		end)

		local launched = false
		local WORDS = { "PAF!", "POF!", "SU!" }
		local TIMES = { 0.6, 0.85, 1.15 }
		for i = 1, 3 do
			G.after(TIMES[i], function()
				if not u.alive then
					return
				end
				S.show("label", spot + UP * (4 + i * 0.6), { tx = WORDS[i], c = c })
				local n, list = S.hit(u, spot, 3.5, (i == 3 and 6 or 3) * k, { knock = (i == 3) and 4 or 10, fx = item.fx, bag = w })
				if i == 3 then
					for j = 1, math.min(#list, 3) do
						local t = list[j].u
						G.knock(t, UP * 55)
						S.show("glyphs", t, { tx = "*", c = GOLD, n = 5, mode = "orbit", dur = 1.4 })
					end
					if n > 0 then
						launched = true
						S.warn(spot, 4, 0.7, GOLD)
					end
				end
			end, "guantoni pugno")
		end
		-- la campanella quando ricade
		G.after(1.95, function()
			if not (u.alive and launched) then
				return
			end
			local bell = S.part({ size = Vector3.new(1.4, 1.4, 1.4), shape = "Ball", pos = spot + UP * 6, color = GOLD, mat = "Metal", life = 1.2 })
			S.anim(1, function(a)
				if bell.Parent then
					bell.CFrame = CFrame.new(spot + UP * 6) * CFrame.Angles(0, 0, math.sin(a * 40) * 0.5)
				end
			end)
			S.show("label", spot + UP * 7.5, { tx = "DING DING!", c = GOLD, size = 1.3 })
			S.hit(u, spot, 4, 3 * k, { knock = 0, stun = 0.8, bag = w })
		end, "guantoni campanella")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return combo(ps, item, w)
		end,
	}
end
