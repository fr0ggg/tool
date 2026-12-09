-- NAVIGARE IN INTERNET (stella O, mount): voli sulla tavola da surf delle onde del web come sempre. Ogni
-- tanto pero' la tavola frena, "NUOVA SCHEDA!", e davanti a te si aprono le schede una dopo l'altra:
-- cinque fogli giganti con la linguetta colorata che si alzano in fila come un muro (la corsia accesa e'
-- l'avviso). "TROPPE SCHEDE!": il muro di fogli corre fino al nemico arricciandosi come un'onda e gli si
-- rovescia addosso. Poi "CHIUDI TUTTO!": i fogli spariscono in una pioggia di coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAGE = Color3.fromRGB(250, 250, 255)
	local TABS = { Color3.fromRGB(60, 140, 255), Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 200, 50), Color3.fromRGB(80, 210, 120), Color3.fromRGB(190, 110, 255) }
	local N = 5

	local function tabs(me, t, rec)
		if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[2] or PAGE
		local c = G.fxColor(item.fx, item.colors[1] or TABS[1])
		S.hold(me, 2.4)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local len = math.clamp((P - A).Magnitude, 8, 30)
		local L = 2.6
		local pages, flaps = {}, {}
		for i = 1, N do
			pages[i] = S.part({ size = Vector3.new(1.9, 0.1, 0.3), color = cP, life = L })
			flaps[i] = S.part({ size = Vector3.new(0.9, 0.6, 0.32), color = (i == 1 and item.colors[1]) or TABS[i], neon = true, life = L })
		end
		-- h[i]: quanto e' alto il foglio i; x: quanto e' andato avanti il muro; tilt: arricciatura
		local st = { h = {}, x = 2, tilt = 0 }
		for i = 1, N do
			st.h[i] = 0
		end
		S.loop(function(dt, t2)
			if not pages[1].Parent then
				return false
			end
			for i = 1, N do
				local hh = 6 * st.h[i]
				local tl = math.clamp(st.tilt * (1 + math.abs(i - 3) * 0.15), 0, 1)
				local W = A + d * st.x + side * (i - 3) * 2
				local cf = CFrame.lookAt(W, W + d) * CFrame.Angles(-tl * math.pi / 2 + math.sin(t2 * 6 + i) * 0.05, 0, 0)
				pages[i].Size = Vector3.new(1.9, math.max(0.1, hh), 0.3)
				pages[i].CFrame = cf * CFrame.new(0, hh / 2, 0)
				flaps[i].CFrame = cf * CFrame.new(-0.45, hh + 0.3, 0)
				flaps[i].Transparency = (st.h[i] > 0.1) and 0 or 1
			end
			return true
		end, L)
		S.say(me.model, "NUOVA SCHEDA!", TABS[1], 0.7)
		for i = 1, 3 do
			S.warn(A + d * (len * i / 3), 4.5, 0.9, c)
		end
		for i = 1, N do
			G.after((i - 1) * 0.1, function()
				S.anim(0.2, function(a)
					st.h[i] = S.ease.back(a)
				end)
			end, "schede su")
		end
		local seen = {}
		S.seq({
			{ 0.6, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.say(me.model, "TROPPE SCHEDE!", TABS[2], 0.6)
				local last = A + d * st.x + UP * 2
				S.anim(0.8, function(a)
					st.x = 2 + (len - 3) * a
					st.tilt = 0.35 * a
					local now = A + d * st.x + UP * 2
					if me.alive then
						S.sweep(me, last, now, 4.5, 4 * k, { knock = 8, fx = item.fx, bag = rec }, seen)
					end
					last = now
				end)
			end },
			{ 0.95, function()
				S.warn(P, 5, 0.75, c)
			end },
			{ 1.4, function()
				S.anim(0.25, function(a)
					st.tilt = 0.35 + 0.65 * a * a
				end)
			end },
			{ 1.7, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CHIUDI TUTTO!", c = TABS[2], size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cP, c2 = TABS[1], n = 18 })
				S.fx("thud", { pos = P, r = 5 })
				S.hit(me, P, 5, 7 * k, { knock = 14, stun = 0.5, fx = item.fx, bag = rec })
			end },
			{ 1.95, function()
				for i = 1, N do
					S.fade(pages[i], 0.3)
					S.fade(flaps[i], 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 30,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return tabs(me, t, rec)
				end,
			}
		end,
	}
end
