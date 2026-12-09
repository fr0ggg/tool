-- LUMACA BANANA (stella N, trap): i due lumaconi gialli che lasciano bava scivolosa restano. In piu' ogni
-- tanto un lumacone dice "NON SONO UNA BANANA!", scivola vicino al nemico e gli fa il giro tutto attorno a
-- gran velocita', lasciando un cerchio di bava gialla (e' l'avviso). Quando il giro si chiude, "CERCHIO
-- CHIUSO!", la bava si stringe come il laccio di un sacchetto e "SLURP!" incolla il nemico al centro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SLIME = Color3.fromRGB(250, 230, 90)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)
	local N = 10

	local function lasso(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local cY = item.colors[1] or SLIME
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(t))
		local R = 5
		local o0 = G.flatDir(P, me.pos)
		if o0.Magnitude < 0.1 then
			o0 = Vector3.new(1, 0, 0)
		end
		local a0 = math.atan2(o0.Z, o0.X)
		local start = P + o0 * R
		S.hold(me, 2.6)
		S.say(model, "NON SONO UNA BANANA!", cY, 0.8)
		local from = me.pos
		S.anim(0.3, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(start, a))
				me.facing = G.flatDir(from, start)
			end
		end)
		local drops = {}
		G.after(0.3, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.warn(P, R, 1.6, c)
			S.anim(1.1, function(a)
				if not me.alive then
					return
				end
				local ang = a0 + a * math.pi * 2
				local o = Vector3.new(math.cos(ang), 0, math.sin(ang))
				me.pos = S.ground(P + o * R)
				me.facing = Vector3.new(-o.Z, 0, o.X)
				local want = math.floor(a * N + 0.5)
				while #drops < want and #drops < N do
					local b = a0 + (#drops / N) * math.pi * 2
					drops[#drops + 1] = { ang = b, p = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.2, 2.2), color = c, mat = "Glass", transp = 0.25, life = 2.6, cf = CFrame.new(P + Vector3.new(math.cos(b), 0, math.sin(b)) * R + UP * 0.08) * VERT }) }
				end
			end)
		end, "lumaca giro")
		G.after(1.45, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(P + UP * 6, "CERCHIO CHIUSO!", cY, 0.6)
			S.anim(0.45, function(a)
				local r = R * (1 - S.ease.inOut(a)) + 0.4
				for i = 1, #drops do
					local dr = drops[i]
					if dr.p.Parent then
						dr.p.CFrame = CFrame.new(P + Vector3.new(math.cos(dr.ang + a), 0, math.sin(dr.ang + a)) * r + UP * (0.08 + a * 0.6)) * VERT
					end
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SLURP!", c = c, size = 1.2 })
				S.fx("pop", { c = c, pos = P + UP, r = 3 })
				local _, list = S.hit(me, P, R, 6 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
				for j = 1, #list do
					S.status(list[j].u, "glue", 1.2, 1, u)
					S.show("tint", list[j].u, { c = cY, dur = 1.2 })
				end
				for i = 1, #drops do
					S.fade(drops[i].p, 0.6)
				end
			end)
		end, "lumaca slurp")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 30, pause = 2.2, next = G.now() + 0.3, fn = function(me, t)
				return lasso(me, t, rec)
			end }
		end,
	}
end
