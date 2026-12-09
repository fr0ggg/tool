-- DISCOTECA (stella H, aura): la musica che fa ballare i nemici resta. In piu' davanti a te si accende la
-- sbarra del LIMBO, tutta luci al neon, retta da due paletti: "LIMBO! QUANTO IN BASSO?". Si abbassa una
-- volta ("PIU' GIU'!"), poi ancora ("ANCORA!"), mentre a terra i cerchi segnano la pista. Poi la sbarra parte
-- di corsa lungo la pista: chi non si abbassa in tempo la prende negli stinchi, "TROPPO ALTO!", vola via e balla.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 70, 200)
	local BLUE = Color3.fromRGB(60, 160, 255)

	local function limbo(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or BLUE
		local d = S.dir(u, ps.aim)
		local side = d:Cross(UP).Unit
		local W = 12 * math.clamp(item.size or 1, 0.8, 1.4)
		local O = S.ground(G.pos(u))
		local st = { f = 3, y = 3.6 }
		local segs = {}
		for i = 1, 4 do
			segs[i] = S.part({ size = Vector3.new(W / 4, 0.4, 0.4), color = (i % 2 == 1) and c1 or c2, neon = true, life = 2.6 })
		end
		local poleA = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.35, 0.35), color = Color3.fromRGB(230, 230, 240), mat = "Metal", life = 2.6 })
		local poleB = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.35, 0.35), color = Color3.fromRGB(230, 230, 240), mat = "Metal", life = 2.6 })
		local function center()
			return O + d * st.f
		end
		S.loop(function(dt, t)
			if not segs[1].Parent then
				return false
			end
			local C = center()
			for i = 1, 4 do
				segs[i].CFrame = CFrame.fromMatrix(C + UP * st.y + side * ((i - 2.5) * W / 4), side, UP)
				segs[i].Color = (math.floor(t * 8 + i) % 2 == 0) and c1 or c2
			end
			poleA.CFrame = CFrame.new(C + side * (W / 2) + UP * 2) * CFrame.Angles(0, 0, math.pi / 2)
			poleB.CFrame = CFrame.new(C - side * (W / 2) + UP * 2) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, 2.6)
		local function lower(to)
			local from = st.y
			S.anim(0.2, function(a)
				st.y = from + (to - from) * S.ease.back(a)
			end)
		end
		S.say(segs[2], "LIMBO! QUANTO IN BASSO?", c1, 0.8)
		S.show("label", center() + UP * 6, { tx = "LIMBO!", c = c1, size = 1.2 })
		S.seq({
			{ 0.35, function()
				lower(2.6)
				S.say(segs[3], "PIU' GIU'!", c2, 0.4)
				for i = 1, 3 do
					local p = S.ground(O + d * (4 + i * 6))
					S.warn(p, W / 2, 0.9, (i % 2 == 1) and c1 or c2)
					S.show("spot", p, { c = (i % 2 == 1) and c1 or c2, r = 2 })
				end
			end },
			{ 0.75, function()
				lower(1.6)
				S.say(segs[2], "ANCORA!", c1, 0.4)
			end },
			{ 1.25, function()
				if not (u.alive and segs[1].Parent) then
					return
				end
				local seen = {}
				S.anim(0.5, function(a)
					st.f = 3 + 20 * a
					local C = center()
					local list = S.targets(u.team, C, W / 2 + 1)
					for i = 1, #list do
						local v = list[i].u
						local rel = G.pos(v) - C
						if not seen[v] and math.abs(rel:Dot(d)) <= 2.5 and math.abs(rel:Dot(side)) <= W / 2 + 0.5 then
							seen[v] = true
							S.hitOne(u, v, 10 * k, { knock = 30, up = 16, fx = item.fx, bag = bag })
							S.status(v, "confuse", 2, 1, u)
							S.show("label", G.pos(v) + UP * 5, { tx = "TROPPO ALTO!", c = c2, size = 0.9 })
							S.show("confetti", G.pos(v) + UP * 3, { c = c1, c2 = c2, n = 14 })
						end
					end
				end, function()
					for i = 1, 4 do
						S.fade(segs[i], 0.4)
					end
					S.fade(poleA, 0.4)
					S.fade(poleB, 0.4)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			limbo(ps, item)
		end,
	}
end
