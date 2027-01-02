-- SARDINA (stella J, summon): il banco di sardine che nuota nell'aria e morsica resta. Ogni tanto pero'
-- le sardine fanno il trucco del banco: "IN FORMAZIONE!", si mettono in fila nell'aria e disegnano un
-- PESCIONE gigante con la bocca spalancata attorno al nemico (gli compare pure un occhio enorme e la coda;
-- a terra il cerchio e' l'avviso). Poi la bocca si chiude di colpo: "GLOM!". E il pescione si sparpaglia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 210, 225)
	local BLACK = Color3.fromRGB(20, 20, 30)
	local WHITE = Color3.fromRGB(250, 250, 255)
	-- posti del contorno: { indietro dalla bocca, altezza }; i primi due sono le labbra
	local SHAPE = { { 1, 6.5 }, { 1, 0.6 }, { 6, 8 }, { 6, 0.2 }, { 11, 6 }, { 11, 1.5 } }

	local function pescione(me, t, rec)
		if rec.pescione or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(110, 190, 255))
		local cS = item.colors[1] or SILVER
		local pack = { me }
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o ~= me and o.alive and o.model and o.model.Parent and #pack < #SHAPE then
				pack[#pack + 1] = o
			end
		end
		rec.pescione = true
		for i = 1, #pack do
			S.hold(pack[i], 2.4)
		end
		local P = S.ground(G.pos(t))
		local f = G.flatDir(me.pos, P)
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, -1)
		end
		local function spot(i, push)
			local sh = SHAPE[i]
			return P - f * (sh[1] - push), sh[2]
		end
		S.say(me.model, "IN FORMAZIONE!", cS, 0.7)
		for i = 1, #pack do
			local o = pack[i]
			local from, h0 = o.pos, o.hover or 0
			local to, h1 = spot(i, 0)
			S.anim(0.45, function(a)
				if o.alive then
					o.pos = from:Lerp(to, a)
					o.hover = h0 + (h1 - h0) * a
					o.facing = f
				end
			end)
		end
		-- occhio e coda del pescione
		local eye = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = WHITE, life = 2.3, transp = 1 })
		local pupil = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = BLACK, life = 2.3, transp = 1 })
		local tail = S.part({ shape = "Wedge", size = Vector3.new(0.4, 5, 3), color = cS, life = 2.3, transp = 1 })
		local st = { push = 0 }
		S.loop(function(dt, tt)
			if not eye.Parent then
				return false
			end
			local E = P - f * (4 - st.push) + UP * 5.2
			eye.CFrame = CFrame.new(E)
			pupil.CFrame = CFrame.new(E + f * 0.8 + UP * math.sin(tt * 6) * 0.2)
			local B = P - f * (13 - st.push) + UP * 3.8
			tail.CFrame = CFrame.lookAt(B, B - f) * CFrame.Angles(0, 0, math.sin(tt * 8) * 0.25) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, 2.3)
		S.seq({
			{ 0.45, function()
				if not S.alive(rec) then
					return
				end
				eye.Transparency = 0
				pupil.Transparency = 0
				tail.Transparency = 0.1
				S.show("label", P + UP * 10, { tx = "PESCIONE!", c = cS, size = 1 })
				S.warn(P, 3.5, 0.9, c)
			end },
			{ 1.35, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 6, { tx = "GLOM!", c = c, size = 1.4 })
				local seen = {}
				local last = {}
				for i = 1, #pack do
					local o = pack[i]
					last[i] = o.pos + UP * (o.hover or 0)
				end
				S.anim(0.2, function(a)
					st.push = 2 * a
					for i = 1, #pack do
						local o = pack[i]
						if o.alive then
							local to, h1 = spot(i, st.push)
							if i <= 2 then
								h1 = h1 + (3.5 - h1) * a
							end
							o.pos = to
							o.hover = h1
							local p = to + UP * h1
							if i <= 2 then
								S.sweep(o, last[i], p, 2, 6 * k, { knock = 18, stun = 0.4, fx = item.fx, bag = rec }, seen)
							end
							last[i] = p
						end
					end
				end, function()
					S.fx("bite", { model = me.model, pos = P + UP * 3 })
					S.shake(P, 0.4)
				end)
			end },
			{ 1.85, function()
				S.fade(eye, 0.3)
				S.fade(pupil, 0.3)
				S.fade(tail, 0.3)
				S.show("sparkle", P + UP * 4, { c = cS, n = 10 })
				for i = 1, #pack do
					local o = pack[i]
					if o.alive then
						local from = o.pos
						local to = P + Vector3.new(math.random(-8, 8), 0, math.random(-8, 8))
						S.anim(0.4, function(a)
							if o.alive then
								o.pos = from:Lerp(to, a)
								o.hover = 3
							end
						end)
					end
				end
			end },
			{ 2.4, function()
				for i = 1, #pack do
					S.release(pack[i])
				end
				rec.pescione = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.sarN = (rec.sarN or 0) + 1
			u.special = {
				every = 8,
				range = 30,
				pause = 2.4,
				next = G.now() + 0.6 + (rec.sarN - 1) * 0.15,
				fn = function(me, t)
					return pescione(me, t, rec)
				end,
			}
		end,
	}
end
