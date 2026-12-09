-- TROTTOLA DA BATTAGLIA (stella O, summon): le due trottole tirate col tirante sbattono i nemici come
-- sempre. Ogni tanto una si ferma e grida "SFIDA NEL CERCHIO!": attorno al nemico si disegna da solo un
-- CERCHIO DI GESSO, come nel vecchio gioco di strada. Lei tira lo spago e lancia dentro una trottolina di
-- latta che lo cozza, "TAC!", rimbalza sul bordo e torna a cozzarlo, "TAC!" (ogni volta il cerchietto
-- sotto di lui avvisa), finche' al terzo colpo lo spinge fuori dal gesso: "FUORI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(245, 245, 235)
	local N = 12
	local R = 6

	local function duel(me, t, rec)
		if rec.ringBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.ringBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local c = G.fxColor(item.fx, cR)
		local L = 3.2
		local C = S.ground(G.pos(t))
		S.hold(me, 2.6)
		S.say(me.model, "SFIDA NEL CERCHIO!", cR, 0.8)
		local chalk = {}
		for i = 1, N do
			local a = i / N * math.pi * 2
			local p = C + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 0.08
			chalk[i] = S.part({ size = Vector3.new(0.4, 0.1, 3.3), color = CHALK, transp = 1, life = L, cf = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a))) })
		end
		S.anim(0.4, function(a)
			for i = 1, N do
				if chalk[i].Parent and i <= a * N + 0.5 then
					chalk[i].Transparency = 0.1
				end
			end
		end)
		local ok, top = pcall(S.model, item, { height = 2 })
		if not ok or not top then
			top = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cR, mat = "Metal" })
		end
		S.remove(top, L)
		local string_ = S.part({ size = Vector3.new(0.12, 0.12, 1), color = CHALK, life = 0.6 })
		local st = { pos = G.pos(me) + UP, ang = 0, tilt = 0.08, spin = 25 }
		S.loop(function(dt)
			if not (top.Parent and S.alive(rec)) then
				return false
			end
			st.ang = st.ang + dt * st.spin
			S.place(top, CFrame.new(st.pos) * CFrame.Angles(st.tilt, st.ang, 0))
			if string_.Parent and me.model and me.model.Parent then
				local a, b = G.pos(me) + UP, st.pos
				string_.Size = Vector3.new(0.12, 0.12, math.max(0.2, (b - a).Magnitude))
				string_.CFrame = CFrame.lookAt((a + b) / 2, b)
			end
			return true
		end, L)
		-- il lancio: lo spago si srotola e la trottolina entra nel cerchio
		local side = G.flatDir(G.pos(me), C)
		if side.Magnitude < 0.1 then
			side = Vector3.new(0, 0, 1)
		end
		local edge = C - side * (R - 1) + UP
		S.say(st.pos, "TIRA!", CHALK, 0.4)
		S.anim(0.4, function(a)
			st.pos = (G.pos(me) + UP):Lerp(edge, a) + UP * math.sin(a * math.pi) * 3
		end)
		-- tre cozzate: quando, danno, spinta
		local hits = { { 1.0, 3, 6 }, { 1.65, 3, 6 }, { 2.35, 8, 34 } }
		local P = C
		for i = 1, #hits do
			local h = hits[i]
			G.after(h[1] - 0.55, function()
				if not (S.alive(rec) and top.Parent) then
					return
				end
				if t.alive and (S.ground(G.pos(t)) - C).Magnitude < R + 2 then
					P = S.ground(G.pos(t))
				end
				S.warn(P, 3, 0.55, (i == 3) and Color3.fromRGB(255, 70, 50) or c)
				if i == 3 then
					S.say(C + UP * 9, "FUORI DAL GESSO!", cR, 0.6)
				end
			end, "trottola avviso")
			G.after(h[1], function()
				if not (S.alive(rec) and top.Parent) then
					return
				end
				local src = (me.alive and me) or S.owner(rec)
				if not src then
					return
				end
				local from = st.pos
				local into = P + UP
				S.anim(0.1, function(a)
					st.pos = from:Lerp(into, a)
				end, function()
					S.show("label", P + UP * 5, { tx = (i == 3) and "FUORI!" or "TAC!", c = (i == 3) and cR or CHALK, size = (i == 3) and 1.4 or 0.9 })
					S.hit(src, P, 3, h[2] * k, { knock = h[3], up = (i == 3) and 8 or 2, fx = item.fx, bag = rec })
					S.fx("pop", { c = CHALK, pos = into, r = 2 })
					-- rimbalzo verso un altro punto del bordo
					local a2 = (i * 2.1) + math.random() * 0.6
					local back = C + Vector3.new(math.cos(a2), 0, math.sin(a2)) * (R - 1) + UP
					S.anim(0.25, function(a)
						st.pos = into:Lerp(back, S.ease.out(a))
					end)
					if i == 3 then
						st.tilt = 0.5
						S.show("confetti", C + UP * 3, { c = cR, c2 = CHALK, n = 12 })
					end
				end)
			end, "trottola cozza")
		end
		G.after(2.8, function()
			for i = 1, N do
				if chalk[i].Parent then
					S.fade(chalk[i], 0.4)
				end
			end
			if top.Parent then
				S.fade(top, 0.4)
			end
		end, "trottola via")
		G.after(4.5, function()
			rec.ringBusy = nil
		end, "trottola fine")
		return true
	end

	return {
		onUnit = function(me, rec)
			me.special = {
				every = 7,
				range = 35,
				pause = 0.5,
				next = G.now() + 0.3,
				fn = function(m, t)
					return duel(m, t, rec)
				end,
			}
		end,
	}
end
