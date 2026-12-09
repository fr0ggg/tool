-- GORGO (stella H, force): il risucchio verso di te resta. Al primo colpo e poi ogni tre, sotto il nemico
-- si apre un mulinello azzurro dove girano tutte le cianfrusaglie che ha inghiottito (uno stivale, una
-- bottiglia, un barile) e gorgoglia "GLU GLU GLU...". Poi rutta tutto fuori: "BLURP!", uno spruzzo lo
-- lancia in aria e le tre cianfrusaglie ricadono una dopo l'altra lungo la strada fra voi due ("TONK!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 150, 230)
	local FOAM = Color3.fromRGB(220, 245, 255)
	local JUNK = { { "shoe", Color3.fromRGB(110, 75, 45) }, { "bottle", Color3.fromRGB(90, 180, 110) }, { "barrel", Color3.fromRGB(140, 95, 55) } }

	local function swirl(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or WATER)
		local P = S.ground(G.pos(e))
		local R = 5
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), color = c, mat = "Glass", transp = 0.35, life = 2.6,
			cf = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2) })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, R, R), color = FOAM, neon = true, transp = 0.5, life = 2.6,
			cf = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
		local junk = {}
		for i = 1, 3 do
			local m = S.prop(JUNK[i][1], "", { JUNK[i][2], FOAM }, 1.6)
			S.remove(m, 2.8)
			junk[i] = m
		end
		local st = { on = true, ang = 0 }
		S.loop(function(dt, t)
			if not (st.on and disc.Parent) then
				return false
			end
			st.ang = st.ang + dt * (3 + t * 4)
			for i = 1, 3 do
				local m = junk[i]
				if m.Parent then
					local a = st.ang + i * math.pi * 2 / 3
					local r = R * (0.85 - t * 0.35)
					local p = P + Vector3.new(math.cos(a) * r, 0.8 - t * 0.5, math.sin(a) * r)
					S.place(m, CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a))) * CFrame.Angles(0, 0, a))
				end
			end
			rim.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(st.ang, 0, math.pi / 2)
			return true
		end, 1.2)
		S.say(P + UP * 5, "GLU GLU GLU...", FOAM, 0.9)
		S.warn(P, R, 1.0, c)
		-- BLURP: lo spruzzo e le cianfrusaglie che ricadono
		G.after(1.05, function()
			st.on = false
			S.fade(disc, 0.6)
			S.fade(rim, 0.4)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "BLURP!", c = c, size = 1.3 })
			S.fx("geyser", { pos = P, r = 3, c = c })
			S.hit(u, P, R, 6 * k, { knock = 10, up = 35, fx = item.fx, bag = w })
			local home = S.ground(G.pos(u))
			for i = 1, 3 do
				local m = junk[i]
				local Q = S.ground(P:Lerp(home, i * 0.22))
				S.warn(Q, 2.5, 0.6 + i * 0.15, c)
				if m.Parent then
					S.fly(m, S.cf(m).Position, Q + UP * 0.8, 0.6 + i * 0.15, 10, function()
						if not u.alive then
							return
						end
						S.show("label", Q + UP * 4, { tx = "TONK!", c = JUNK[i][2], size = 0.7 })
						S.fx("drop", { pos = Q, c = c })
						S.hit(u, Q, 2.5, 4 * k, { knock = 20, fx = item.fx, bag = w })
						S.fade(m, 0.5)
					end, 1)
				end
			end
		end, "gorgo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			swirl(ps, item, w)
		end,
	}
end
