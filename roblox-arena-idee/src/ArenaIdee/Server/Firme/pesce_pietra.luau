-- PESCE PIETRA (stella P, trap): i sassi-trappola che pungono restano. In piu' accanto al nemico rotola un
-- SASSO grigio col ciuffo di muschio: "SONO UN SASSO." Non si muove... ma appena nessuno guarda fa un
-- passetto avanti, "TOC...", "TOC...", "TOC!". Al terzo passo e' sotto i piedi del nemico (cerchio): si
-- aprono due occhietti brontoloni, "CHI MI PESTA?!", il sasso si gonfia, rizza le pinne a spuntoni e
-- salta su sbuffando: "LASCIATEMI IN PACE!". Poi si rimette giu' tutto offeso: "...SONO UN SASSO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(130, 125, 115)
	local MOSS = Color3.fromRGB(90, 140, 60)
	local SPINE = Color3.fromRGB(170, 120, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or STONE
			local cS = item.colors[2] or SPINE
			local c = G.fxColor(item.fx, MOSS)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local rock = S.part({ shape = "Ball", size = Vector3.new(2.6, 1.8, 2.2), color = cR, mat = "Slate", life = L })
				local moss = S.part({ shape = "Ball", size = Vector3.new(1.2, 0.5, 1), color = MOSS, mat = "Grass", life = L })
				local eyes, brows, spines = {}, {}, {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.new(1, 1, 0.8), neon = true, transp = 1, life = L })
					brows[i] = S.part({ size = Vector3.new(0.7, 0.15, 0.15), color = Color3.fromRGB(50, 45, 40), transp = 1, life = L })
				end
				for i = 1, 6 do
					spines[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.1, 0.8), color = cS, mat = "SmoothPlastic", life = L })
				end
				local st = { pos = P + side * 6, puff = 0, spike = 0, eyes = 0, hop = 0, look = d }
				S.loop(function(dt, t)
					if not rock.Parent then
						return false
					end
					local s = 1 + 0.45 * st.puff
					local wob = math.sin(t * 40) * 0.08 * st.puff
					local base = CFrame.lookAt(st.pos, st.pos - st.look) * CFrame.new(0, 0.8 * s + st.hop, 0)
					rock.Size = Vector3.new(2.6 * s + wob, 1.8 * s, 2.2 * s - wob)
					rock.CFrame = base
					moss.CFrame = base * CFrame.new(0.3, 0.85 * s, 0.2)
					for i = 1, 2 do
						local x = (i == 1) and -0.5 or 0.5
						eyes[i].Transparency = 1 - st.eyes
						brows[i].Transparency = 1 - st.eyes
						eyes[i].CFrame = base * CFrame.new(x * s, 0.35 * s, -1 * s)
						brows[i].CFrame = base * CFrame.new(x * s, 0.7 * s, -1.05 * s) * CFrame.Angles(0, 0, (i == 1) and -0.5 or 0.5)
					end
					for i = 1, 6 do
						local a = (i - 3.5) * 0.45
						local h = 0.1 + 1.6 * st.spike
						spines[i].Size = Vector3.new(0.3, h, 0.8)
						spines[i].CFrame = base * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.85 * s + h / 2, 0.2)
					end
					return true
				end, L)
				-- arriva rotolando da lontano, come un sasso qualsiasi
				local r0 = st.pos
				local r1 = P + side * 10
				S.anim(0.35, function(a)
					st.pos = r1:Lerp(r0, S.ease.out(a))
					st.hop = math.abs(math.sin(a * math.pi * 2)) * 0.4
				end)
				S.say(P + side * 6 + UP * 4, "SONO UN SASSO.", cR, 0.9)
				local Q
				local function step(n)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e2 = S.enemy(u, 50)
					local goal = S.ground(e2 and G.pos(e2) or P)
					local from = st.pos
					local to = from:Lerp(goal, 1 / (4 - n))
					st.look = G.flatDir(to, goal).Magnitude > 0.1 and G.flatDir(to, goal) or st.look
					S.anim(0.18, function(a)
						st.pos = from:Lerp(to, a)
						st.hop = math.sin(a * math.pi) * 0.6
					end)
					S.show("label", to + UP * 3.5, { tx = (n == 3) and "TOC!" or "TOC...", c = cR, size = 0.6 + n * 0.1 })
					if n == 3 then
						Q = goal
						S.warn(Q, 3.8, 0.8, c)
					end
				end
				S.seq({
					{ 0.6, function() step(1) end },
					{ 0.95, function() step(2) end },
					{ 1.3, function() step(3) end },
					{ 1.6, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.2, function(a)
							st.eyes = a
						end)
						S.anim(0.4, function(a)
							st.puff = S.ease.back(a)
						end)
						S.say(rock, "CHI MI PESTA?!", Color3.fromRGB(255, 120, 80), 0.6)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive and Q) then
							return
						end
						S.anim(0.15, function(a)
							st.spike = S.ease.back(a)
						end)
						S.anim(0.4, function(a)
							st.hop = math.sin(a * math.pi) * 2.5
						end)
						S.show("label", Q + UP * 6, { tx = "LASCIATEMI IN PACE!", c = cS, size = 1.1 })
						S.show("smoke", Q + UP * 1.5, { c = MOSS, n = 6 })
						S.hit(u, Q, 3.8, 9 * k, { knock = 18, up = 35, fx = item.fx, bag = rec })
						S.warn(Q, 4.5, 0.6, c)
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive and Q) then
							return
						end
						S.show("label", Q + UP * 4, { tx = "SBUFF!", c = MOSS, size = 0.9 })
						S.show("smoke", Q + UP, { c = MOSS, n = 10 })
						S.hit(u, Q, 4.5, 3 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 3, function()
						S.anim(0.4, function(a)
							st.puff = 1 - a
							st.spike = 1 - a
							st.eyes = 1 - a
						end)
						S.say(rock, "...SONO UN SASSO.", cR, 0.7)
					end },
					{ 3.5, function()
						S.fade(rock, 0.25)
						S.fade(moss, 0.25)
						for i = 1, 6 do
							S.fade(spines[i], 0.25)
						end
					end },
				})
			end, "pesce_pietra")
		end,
	}
end
