-- BARCA (stella D, cavalcatura): la barca naviga sul prato in cima a un'onda che si crea da sola ("ISSA!").
-- I due remi vogano da soli e, arrivata dal nemico, ogni remo si alza e cala in testa a chi c'e' davanti:
-- "TONK!" (cerchio d'avviso prima di ogni remata). Alla fine la barca salta, si capovolge in aria e
-- ricade a chiglia in su sopra il nemico: "GLUB!", lui resta intrappolato sotto per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WAVE = Color3.fromRGB(70, 160, 230)
	local FOAM = Color3.fromRGB(235, 250, 255)
	local OAR = Color3.fromRGB(150, 100, 55)

	local function setVisible(model, on, saved)
		if on then
			for i = 1, #saved do
				if saved[i][1].Parent then
					saved[i][1].Transparency = saved[i][2]
				end
			end
			return saved
		end
		local out = {}
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 1 then
				out[#out + 1] = { d, d.Transparency }
				d.Transparency = 1
			end
		end
		return out
	end

	local function voyage(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WAVE)
		local h = math.clamp(me.height or 3, 2, 8)
		local w = math.clamp((me.radius or 2) * 0.7, 1, 4)
		S.hold(me, 5.2)
		S.say(model, "ISSA!", FOAM, 0.8)
		-- l'onda sotto la chiglia e i due remi
		local wave = S.part({ shape = "Wedge", size = Vector3.new(w * 2.6, 1.6, 4), color = c, mat = "Glass", transp = 0.25, life = 5.4 })
		local oars = {}
		for i = 1, 2 do
			oars[i] = S.part({ size = Vector3.new(0.35, 0.35, h * 1.3), color = item.colors[1] or OAR, life = 5.4 })
		end
		local st = { row = 0, lift = { 0, 0 } }
		S.loop(function(dt)
			if not (me.alive and wave.Parent and S.alive(rec)) then
				S.remove(wave)
				S.remove(oars[1])
				S.remove(oars[2])
				return false
			end
			st.row = st.row + dt * 7
			local base = S.face(me.pos, me.facing)
			wave.CFrame = base * CFrame.new(0, 0.5, w * 0.9) * CFrame.Angles(0, math.pi, 0)
			for i = 1, 2 do
				local sgn = (i == 1) and -1 or 1
				local sw = math.sin(st.row + i * math.pi) * 0.6
				oars[i].CFrame = base * CFrame.new(sgn * w, h * 0.45, 0) * CFrame.Angles(-st.lift[i], sgn * sw, sgn * 0.5) * CFrame.new(sgn * h * 0.3, 0, 0)
			end
			return true
		end, 6)
		-- naviga verso il nemico
		local from = me.pos
		local goal = S.ground(G.pos(t) - G.flatDir(from, G.pos(t)) * (h + 2))
		me.facing = G.flatDir(from, goal)
		S.anim(1, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(goal, S.ease.inOut(a)))
				if math.floor(a * 10) % 3 == 0 then
					S.show("sparkle", me.pos, { c = FOAM, n = 2 })
				end
			end
		end)
		-- due remate in testa
		local function tonk(i, at)
			S.seq({
				{ at, function()
					if not (me.alive and t.alive) then
						return
					end
					local p = S.ground(G.pos(t))
					me.facing = G.flatDir(me.pos, p)
					S.warn(p, 3.2, 0.6, OAR)
					S.anim(0.6, function(a) st.lift[i] = -1.2 * a end)
					G.after(0.6, function()
						S.anim(0.12, function(a) st.lift[i] = -1.2 + 2.2 * a end)
						if me.alive and S.alive(rec) then
							S.show("label", p + UP * 4, { tx = "TONK!", c = OAR })
							S.hit(me, p, 3.2, 5 * k, { knock = 15, stun = 0.3, fx = item.fx, bag = rec })
						end
						G.after(0.3, function() st.lift[i] = 0 end, "barca")
					end, "barca")
				end },
			})
		end
		tonk(1, 1.05)
		tonk(2, 2.05)
		-- il capovolgimento: la barca vera sparisce, uno scafo a chiglia in su vola sul nemico
		S.seq({ { 3.1, function()
			if not (me.alive and t.alive and S.alive(rec)) then
				return
			end
			local land = S.ground(G.pos(t))
			S.warn(land, w + 2.5, 0.8, c)
			S.say(model, "SI GIRA!", FOAM, 0.8)
			local saved = setVisible(model, false)
			local hull = S.model(item, { height = h })
			S.remove(hull, 3)
			local start = me.pos + UP * (h * 0.5)
			local face = G.flatDir(start, land)
			S.anim(0.8, function(a)
				if hull.Parent then
					local p = start:Lerp(land + UP * (h * 0.9), a) + UP * (7 * 4 * a * (1 - a))
					S.place(hull, S.face(p, face) * CFrame.Angles(0, 0, math.pi * S.ease.out(a)))
				end
			end, function()
				if S.alive(rec) and me.alive then
					S.fx("geyser", { pos = land, r = w + 2, c = c })
					S.show("label", land + UP * (h + 2), { tx = "GLUB!", c = FOAM })
					local _, list = S.hit(me, land, w + 2.5, 9 * k, { knock = 0, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "stun", 1.4, 1, me)
					end
				end
				G.after(1.4, function()
					if hull.Parent then
						S.fade(hull, 0.3)
					end
					setVisible(model, true, saved)
				end, "barca")
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 28,
				pause = 4.8,
				fn = function(me, t)
					return voyage(me, t, rec)
				end,
			}
		end,
	}
end
