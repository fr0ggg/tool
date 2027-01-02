-- LIMBO (stella I, buff): diventi piccolissimo e veloce come sempre. In piu' la sfida passa al nemico:
-- attorno a lui si piantano due paletti e sopra la sua testa compare l'asta a strisce. "QUANTO IN BASSO
-- PUOI ANDARE?": l'asta scende a scatti proprio su di lui, "PIU' GIU'!", "ANCORA!", schiacciandolo un
-- po' alla volta. All'ultimo scatto cala fino a terra: "ZERO CENTIMETRI!", e lui resta rimpicciolito
-- per un attimo, costretto a fare il limbo anche lui.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 210, 40)
	local RED = Color3.fromRGB(220, 50, 40)
	local WOOD = Color3.fromRGB(130, 90, 50)
	local SEG = 6

	local function challenge(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or YEL, item.colors[2] or RED }
		local c = G.fxColor(item.fx, cols[2])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 10
		local R = 4.5
		-- due paletti piantati ai lati del nemico
		local posts = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			local B = P + side * s * (L / 2 + 0.3)
			posts[i] = S.part({ size = Vector3.new(0.5, 8, 0.5), cf = CFrame.new(B + UP * 4), color = WOOD, mat = "Wood", life = 3.6 })
			S.fx("spikes", { c = WOOD, pos = B, r = 1 })
		end
		-- l'asta a strisce
		local segs = {}
		for i = 1, SEG do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(L / SEG, 0.45, 0.45), color = cols[(i % 2) + 1], life = 3.6 })
		end
		local st = { h = 7.5, wob = 0 }
		S.loop(function(dt, t)
			if not segs[1].Parent then
				return false
			end
			st.wob = st.wob * 0.9
			for i = 1, SEG do
				local x = (i - 0.5) / SEG * L - L / 2
				local p = P + side * x + UP * (st.h + math.sin(t * 30) * st.wob * (1 - math.abs(x) / L * 2))
				segs[i].CFrame = CFrame.lookAt(p, p + side) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return t < 3.5
		end, 3.6)
		S.say(P + UP * 9, "QUANTO IN BASSO PUOI ANDARE?", cols[1], 1)
		S.title(u, "LIMBO!", cols[1])
		S.warn(P, R, 1, c)
		local function drop(to, time)
			local from = st.h
			S.anim(time, function(a)
				st.h = from + (to - from) * S.ease.bounce(a)
			end, function()
				st.wob = 0.5
			end)
		end
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				drop(4.2, 0.25)
				S.show("label", P + UP * 7, { tx = "PIU' GIU'!", c = cols[1], size = 1 })
				S.hit(u, P, R, 3 * k, { knock = 2, slow = 1, fx = item.fx, bag = bag })
				S.warn(P, R, 0.6, c)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				drop(2.4, 0.25)
				S.show("label", P + UP * 6, { tx = "ANCORA!", c = cols[2], size = 1.1 })
				S.hit(u, P, R, 4 * k, { knock = 2, slow = 1, fx = item.fx, bag = bag })
				S.warn(P, R, 0.7, c)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				drop(0.4, 0.2)
				S.show("label", P + UP * 6, { tx = "ZERO CENTIMETRI!", c = c, size = 1.3 })
				S.fx("quake", { pos = P, r = R + 2 })
				S.shake(P, 0.7)
				local _, list = S.hit(u, P, R, 8 * k, { knock = 14, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "shrink", 2, 1, u)
				end
				if u.model then
					S.say(u.model, "IO CI PASSO SOTTO!", cols[1], 0.8)
				end
			end },
			{ 3.0, function()
				for i = 1, SEG do
					S.fade(segs[i], 0.4)
				end
				S.fade(posts[1], 0.4)
				S.fade(posts[2], 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			challenge(ps, item)
		end,
	}
end
