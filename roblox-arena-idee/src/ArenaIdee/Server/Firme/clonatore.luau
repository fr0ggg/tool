-- CLONATORE (stella H, summon): le tre copie si buttano nella mischia come sempre. Ogni tanto una grida
-- "TUTTI PER MANO!": accanto al nemico spunta un paletto ciano, la prima copia lo afferra e le altre si
-- prendono per mano in fila, come al parco. "PIU' VELOCI!": la catena gira attorno al paletto sempre piu'
-- in fretta (il cerchio e' dove passera' la coda) e l'ultima copia viene sbattuta come la punta di una
-- frusta: "CODA!", e il nemico vola via. Poi si lasciano le mani e tornano a menare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(70, 220, 240)
	local SP = 3

	local function chain(me, t, rec)
		if rec.chainBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CYAN)
		local list = { me }
		for i = 1, #rec.units do
			local v = rec.units[i]
			if v ~= me and v.alive and v.model and v.model.Parent and #list < 3 then
				list[#list + 1] = v
			end
		end
		rec.chainBusy = true
		G.after(3, function()
			rec.chainBusy = nil
		end, "clonatore")
		local n = #list
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = SP * n
		local X = S.ground(P - side * R)
		-- angolo 0 = la fila punta verso di te (-d); a 90 gradi la coda passa sul nemico (+side)
		local st = { ang = 0 }
		local function at(i, ang)
			return S.ground(X + (-d * math.cos(ang) + side * math.sin(ang)) * (SP * i))
		end
		local post = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = c, neon = true, life = 2.6,
			cf = CFrame.new(X + UP * 2) * CFrame.Angles(0, 0, math.pi / 2) })
		local links = {}
		for i = 1, n do
			links[i] = S.part({ size = Vector3.new(0.3, 0.3, SP), color = c, neon = true, transp = 1, life = 2.6 })
		end
		S.say(me.model, "TUTTI PER MANO!", c, 0.8)
		S.warn(P, 3.5, 1.6, c)
		for i = 1, n do
			local v = list[i]
			S.hold(v, 2.2)
			local A = v.pos
			local B = at(i, 0)
			S.anim(0.5, function(a)
				if v.alive then
					v.pos = S.ground(A:Lerp(B, a))
					v.hover = 3 * math.sin(a * math.pi)
					v.facing = side
				end
			end)
		end
		local holding = false
		G.after(0.5, function()
			holding = true
		end, "clonatore")
		local seen = {}
		local tail = list[n]
		local last = tail.pos
		S.loop(function()
			if not post.Parent then
				return false
			end
			for i = 1, n do
				local a = (i == 1) and (X + UP * 2) or (list[i - 1].pos + UP * 2)
				local b = list[i].pos + UP * 2
				links[i].Transparency = holding and 0 or 1
				links[i].Size = Vector3.new(0.3, 0.3, math.max(0.2, (b - a).Magnitude))
				links[i].CFrame = CFrame.lookAt((a + b) / 2, b)
			end
			if holding then
				for i = 1, n do
					local v = list[i]
					if v.alive then
						v.pos = at(i, st.ang)
						v.facing = (side * math.cos(st.ang) + d * math.sin(st.ang))
					end
				end
				if st.ang > 0.6 and tail.alive and S.alive(rec) then
					S.sweep(tail, last + UP * 1.5, tail.pos + UP * 1.5, 2.5, 7 * k, { knock = 34, up = 12, fx = item.fx, bag = rec }, seen)
				end
				last = tail.pos
			end
			return S.alive(rec)
		end, 2.6)
		S.seq({
			{ 0.6, function()
				S.say(tail.model or X, "PIU' VELOCI!", c, 0.6)
				S.anim(0.7, function(a)
					st.ang = -0.35 * math.sin(a * math.pi)
				end)
			end },
			{ 1.35, function()
				S.anim(0.4, function(a)
					st.ang = 2.3 * a * a
				end)
			end },
			{ 1.6, function()
				S.show("label", P + UP * 6, { tx = "CODA!", c = c, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = c, n = 12 })
			end },
			{ 2.0, function()
				holding = false
				for i = 1, n do
					list[i].hover = 0
					S.release(list[i])
				end
				S.fade(post, 0.3)
				for i = 1, n do
					S.fade(links[i], 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 1,
				next = G.now() + 0.8,
				fn = function(me, t)
					return chain(me, t, rec)
				end,
			}
		end,
	}
end
