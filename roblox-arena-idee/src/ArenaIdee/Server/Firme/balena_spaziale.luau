-- BALENA SPAZIALE (stella L, mount): il gigante gentile nuota tra le stelle e carica come sempre. Ogni
-- tanto si ferma e chiama la sua NIDIATA: "UUUOOOMMM~". Attorno al nemico arrivano nuotando tre balenottere
-- trasparenti che gli girano in tondo (l'anello e' l'avviso) e cantano una nota ciascuna: "DO~", "MI~",
-- "SOL~". Poi si tuffano tutte insieme al centro e l'ACCORDO esplode in un'onda di suono che sbalza in
-- aria chi c'e' sotto. Le piccole salutano e tornano tra le stelle: "ALLA PROSSIMA COMETA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(40, 60, 140)
	local GLOW = Color3.fromRGB(90, 220, 255)
	local NOTES = { { "DO~", Color3.fromRGB(255, 150, 200) }, { "MI~", Color3.fromRGB(150, 255, 190) }, { "SOL~", Color3.fromRGB(255, 230, 120) } }

	local function choir(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or NIGHT
		local cG = item.colors[2] or GLOW
		local c = G.fxColor(item.fx, cG)
		S.hold(me, 3)
		local T = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, T)
		local R = 5.5
		S.say(model, "UUUOOOMMM~", cG, 1)
		S.show("ring", model, { c = cG, r = 6 })
		S.warn(T, R, 1.6, c)
		local babies = {}
		for i = 1, 3 do
			babies[i] = {
				S.part({ shape = "Cylinder", size = Vector3.new(3, 1.6, 1.6), color = cB, transp = 0.35, mat = "Glass", life = 2.6 }),
				S.part({ size = Vector3.new(1.8, 0.2, 0.8), color = cG, neon = true, transp = 0.3, life = 2.6 }),
			}
		end
		local st = { r = R + 8, y = 7, ang = 0 }
		S.loop(function(dt, tt)
			if not (babies[1][1].Parent and S.alive(rec)) then
				return false
			end
			st.ang = st.ang + dt * 2.2
			for i = 1, 3 do
				local b = babies[i]
				local a = st.ang + i * math.pi * 2 / 3
				local p = T + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (st.y + math.sin(tt * 4 + i) * 0.5)
				local tan = Vector3.new(-math.sin(a), 0, math.cos(a))
				local cf = CFrame.lookAt(p, p + tan) * CFrame.Angles(0, 0, math.sin(tt * 3 + i) * 0.2)
				if b[1].Parent then
					b[1].CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
					b[2].CFrame = cf * CFrame.new(0, 0, 1.9) * CFrame.Angles(math.sin(tt * 8 + i) * 0.4, 0, 0)
				end
			end
			return true
		end, 2.6)
		S.anim(0.5, function(a)
			st.r = R + 8 * (1 - S.ease.out(a))
			st.y = 2.5 + 4.5 * (1 - a)
		end)
		for i = 1, 3 do
			S.seq({ { 0.5 + (i - 1) * 0.3, function()
				local b = babies[i][1]
				if b.Parent and S.alive(rec) then
					S.show("label", b, { tx = NOTES[i][1], c = NOTES[i][2], size = 0.9 })
					S.show("ring", b.Position, { c = NOTES[i][2], r = 2.5 })
				end
			end } })
		end
		S.seq({
			{ 1.4, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.25, function(a)
					st.r = R * (1 - a)
					st.y = 2.5 - 1.5 * a
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", T + UP * 7, { tx = "ACCORDO!", c = cG, size = 1.4 })
					S.fx("nova", { c = cG, pos = T + UP, r = R + 1 })
					S.show("ring", T + UP * 0.5, { c = c, r = R + 2 })
					S.show("glyphs", T + UP * 3, { tx = "~", c = cG, n = 8 })
					S.hit(me, T, R, 10 * k, { knock = 24, up = 16, fx = item.fx, bag = rec })
				end)
			end },
			{ 1.9, function()
				if not S.alive(rec) then
					return
				end
				S.say(T + UP * 5, "ALLA PROSSIMA COMETA!", cG, 0.7)
				S.anim(0.6, function(a)
					st.r = R * 0.6 * a
					st.y = 1 + 14 * a * a
				end)
				for i = 1, 3 do
					if babies[i][1].Parent then
						S.fade(babies[i][1], 0.6)
						S.fade(babies[i][2], 0.6)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 8, range = 26, pause = 2.8, next = G.now() + 0.5, fn = function(me, t)
				return choir(me, t, rec)
			end }
		end,
	}
end
