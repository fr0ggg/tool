-- TRIDACNA (stella P, trap): la conchiglia-trappola che si chiude di scatto resta. In piu' una tridacna
-- gigante turchese sbuca davanti a te e va verso il nemico A SCHIOCCHI, come una nacchera: "CLAC!" e
-- salta, "CLAC!" e salta, e dove atterra (il cerchio avvisa) il pavimento trema. Al terzo salto si
-- spalanca a mezz'aria mostrando il mantello a colori e gli piomba addosso: "CIAK!", lo lascia
-- stordito, poi batte le valve tutta fiera: "CLAC-CLAC! BRAVA ME!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(230, 225, 210)
	local MANTLE = Color3.fromRGB(60, 200, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cS = item.colors[2] or SHELL
			local cM = item.colors[1] or MANTLE
			local c = G.fxColor(item.fx, cM)
			local L = 3.6
			local low = S.part({ shape = "Ball", size = Vector3.new(4, 1.3, 3) * sz, color = cS, mat = "Marble", life = L })
			local up = S.part({ shape = "Ball", size = Vector3.new(4, 1.3, 3) * sz, color = cS, mat = "Marble", life = L })
			local mantle = S.part({ shape = "Ball", size = Vector3.new(3.4, 0.6, 2.4) * sz, color = cM, neon = true, life = L })
			local ridges = {}
			for i = 1, 3 do
				ridges[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.7, 2.8) * sz, color = cM, mat = "Marble", life = L })
			end
			local st = { pos = S.ground(spot), open = 0, face = dir }
			S.loop(function(dt, t)
				if not low.Parent then
					return false
				end
				local f = st.face.Magnitude > 0.1 and st.face or Vector3.new(0, 0, -1)
				local base = CFrame.lookAt(st.pos, st.pos + f) * CFrame.new(0, 0.6 * sz, 0)
				low.CFrame = base
				-- cardine dietro (+Z): la valva di sopra si apre verso l'alto
				local hinge = base * CFrame.new(0, 0.2, 1.4 * sz) * CFrame.Angles(math.rad(st.open), 0, 0) * CFrame.new(0, 0.3, -1.4 * sz)
				up.CFrame = hinge
				for i = 1, 3 do
					ridges[i].CFrame = hinge * CFrame.new((i - 2) * 1.1 * sz, 0.4 * sz, 0)
				end
				mantle.CFrame = base * CFrame.new(0, 0.45, 0)
				mantle.Transparency = (st.open > 10) and 0 or 1
				return true
			end, L)
			local function hop(to, t, deg)
				local from = st.pos
				st.face = G.flatDir(from, to)
				S.anim(t, function(a)
					st.pos = from:Lerp(to, a) + UP * math.sin(a * math.pi) * (3 + deg / 30)
					st.open = deg * math.sin(a * math.pi)
				end, function()
					st.open = 0
				end)
			end
			S.say(low, "CLAC CLAC!", cM, 0.6)
			local P
			local function jump(n)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local goal = S.ground(e and G.pos(e) or (spot + dir * 12))
				local from = st.pos
				local to = n == 3 and goal or from:Lerp(goal, n == 1 and 0.4 or 0.6)
				P = to
				S.warn(to, n == 3 and 4.5 * sz or 3, n == 3 and 0.75 or 0.55, c)
				hop(to, n == 3 and 0.75 or 0.55, n == 3 and 95 or 45)
				S.show("label", from + UP * 4, { tx = "CLAC!", c = cS, size = 0.8 })
			end
			local function land(n)
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				S.fx("thud", { pos = P, r = 3 })
				if n < 3 then
					S.hit(u, P, 3, 3 * k, { knock = 8, fx = item.fx, bag = rec })
				else
					S.fx("quake", { pos = P, r = 5 * sz })
					S.show("label", P + UP * 6, { tx = "CIAK!", c = cM, size = 1.3 })
					S.show("ring", P + UP * 0.5, { c = cM, r = 5 * sz, dur = 0.4 })
					S.hit(u, P, 4.5 * sz, 9 * k, { knock = 16, stun = 0.8, fx = item.fx, bag = rec })
				end
			end
			S.seq({
				{ 0.25, function() jump(1) end },
				{ 0.8, function() land(1) end },
				{ 0.9, function() jump(2) end },
				{ 1.45, function() land(2) end },
				{ 1.55, function() jump(3) end },
				{ 2.3, function() land(3) end },
				{ 2.6, function()
					S.say(low, "CLAC-CLAC! BRAVA ME!", cM, 0.8)
					S.anim(0.6, function(a)
						st.open = 35 * math.abs(math.sin(a * math.pi * 3))
					end)
				end },
				{ 3.2, function()
					S.fade(low, 0.35)
					S.fade(up, 0.35)
					S.fade(mantle, 0.35)
					for i = 1, 3 do
						S.fade(ridges[i], 0.35)
					end
				end },
			})
		end,
	}
end
