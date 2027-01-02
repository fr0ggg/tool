-- TRIREME (stella I, cavalcatura): la nave a remi naviga sul prato e i suoi arcieri tirano come sempre.
-- Ogni tanto si ferma di fianco al nemico e grida "REMI FUORI!": da quel lato spuntano quattro remi lunghi
-- che si alzano tutti insieme sopra la striscia d'avviso. Al tempo del capovoga "ISSA!" calano e spazzano
-- il prato in una sola remata, poi una seconda ancora piu' forte, "OH-ISSA!", che lancia via chi c'e' sotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local SPRAY = Color3.fromRGB(180, 225, 255)
	local N = 4

	local function row(me, t, rec)
		local model = me.model
		if me.remata or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.9, 1.5)
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(220, 60, 50))
		local C0 = S.ground(me.pos)
		local s = G.flatDir(C0, G.pos(t))
		if s.Magnitude < 0.5 then
			s = Vector3.new(0, 0, -1)
		end
		local tan = s:Cross(UP)
		local dist = Vector3.new(G.pos(t).X - C0.X, 0, G.pos(t).Z - C0.Z).Magnitude
		local hullW = 2.5 * sz
		local L = math.clamp(dist - hullW + 4, 8, 17)
		local H = S.height(model) * 0.35
		me.remata = true
		S.hold(me, 3.1)
		me.facing = tan
		S.say(model, "REMI FUORI!", Color3.fromRGB(255, 240, 200), 0.9)
		local oars = {}
		for i = 1, N do
			oars[i] = S.part({ size = Vector3.new(0.4, 0.4, L), color = item.colors[1] or WOOD, mat = "Wood", life = 3.2 })
		end
		local st = { lift = -0.3, sweep = -0.5 }
		local function pivot(i)
			return C0 + UP * H + s * hullW + tan * ((i - (N + 1) / 2) * 3 * sz)
		end
		local function drawOars()
			local dv = (s * math.cos(st.sweep) + tan * math.sin(st.sweep)) * math.cos(st.lift) + UP * math.sin(st.lift)
			for i = 1, N do
				local p = pivot(i)
				oars[i].CFrame = CFrame.lookAt(p + dv * (L / 2), p + dv * L)
			end
		end
		drawOars()
		S.loop(function()
			if not (oars[1].Parent and me.alive and S.alive(rec)) then
				return false
			end
			drawOars()
			return true
		end, 3.2)
		-- striscia d'avviso lungo il fianco
		local mid = S.ground(C0 + s * (hullW + L * 0.6))
		local lane = S.part({ size = Vector3.new(L * 0.9, 0.1, 13 * sz), cf = CFrame.lookAt(mid + UP * 0.08, mid + UP * 0.08 + tan), color = c, neon = true, transp = 0.55, life = 2.4 })
		S.warn(S.ground(G.pos(t)), 3.5, 0.9, c)
		S.anim(0.5, function(a)
			st.lift = -0.3 + 0.95 * S.ease.out(a)
		end)
		local function stroke(word, dmg, up, big)
			if not (me.alive and S.alive(rec) and oars[1].Parent) then
				return
			end
			S.say(model, word, Color3.fromRGB(255, 240, 200), 0.6)
			S.anim(0.3, function(a)
				st.lift = 0.65 - 0.75 * S.ease.inOut(math.min(1, a * 2))
				st.sweep = -0.5 + 1.0 * a
			end, function()
				S.anim(0.4, function(a)
					st.lift = -0.1 + 0.75 * a
					st.sweep = 0.5 - 1.0 * a
				end)
			end)
			G.after(0.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local A = mid - tan * 6.5 * sz
				local B = mid + tan * 6.5 * sz
				S.show("smoke", mid, { c = SPRAY, n = 3 })
				S.show("label", mid + UP * 5, { tx = big and "SPLASSH!" or "SPLASH!", c = SPRAY, size = big and 1.2 or 0.9 })
				S.line(me, A, B, L * 0.5, dmg * k, { knock = big and 35 or 15, up = up, fx = item.fx, bag = rec })
			end, "trireme remata")
		end
		S.seq({
			{ 0.9, function()
				stroke("ISSA!", 6, 0, false)
			end },
			{ 1.5, function()
				if me.alive and S.alive(rec) then
					S.warn(mid, L * 0.5, 0.6, c)
				end
			end },
			{ 2.1, function()
				stroke("OH-ISSA!", 9, 25, true)
			end },
			{ 2.8, function()
				for i = 1, N do
					S.fade(oars[i], 0.3)
				end
				S.remove(lane)
				me.remata = nil
			end },
		})
		G.after(3.2, function()
			me.remata = nil
		end, "trireme fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 20,
				pause = 3,
				next = G.now() + 0.5,
				fn = function(me, t)
					return row(me, t, rec)
				end,
			}
		end,
	}
end
