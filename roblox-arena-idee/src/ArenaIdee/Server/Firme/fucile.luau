-- FUCILE (stella B, arma): al primo colpo e poi ogni 3, il colpo di precisione. Ti abbassi a mirare
-- ("RESPIRA..."): una lente di mirino appare davanti alla canna, la mira si blocca e un laser sottile segna
-- la linea (0,5 s, l'avviso). Poi il colpo parte e attraversa fino a tre nemici in fila lasciando una scia di
-- luce dorata; il bossolo salta fuori girando e cade a terra con un "TINK!". Gli altri colpi sono normali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 220, 110)
	local LASER = Color3.fromRGB(255, 40, 60)
	local BRASS = Color3.fromRGB(210, 170, 70)
	local GLASS = Color3.fromRGB(150, 220, 255)

	-- bocca dell'arma (se l'arma in mano non e' ancora al suo posto, davanti al petto)
	local function muzzleOf(u)
		local m = G.muzzle and G.muzzle(u)
		local chest = u.root.Position + UP * 1.5
		if typeof(m) ~= "Vector3" or (m - chest).Magnitude > 8 then
			return chest + u.root.CFrame.LookVector * 1.5
		end
		return m
	end

	local function snipe(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local aim = S.aim(u, ps.aim, 90)
		local first = G.nearestEnemy(u.team, aim, 15)
		local from0 = muzzleOf(u)
		local goal = first and G.pos(first) or aim
		local d = goal - from0
		if d.Magnitude < 1 then
			return false
		end
		local dirv = d.Unit
		S.say(u.model, "RESPIRA...", GLASS, 0.6)
		-- lente del mirino davanti alla canna
		local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4, 1.4), color = GLASS, neon = true, transp = 0.5, life = 1.1 })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.6, 1.6), color = Color3.fromRGB(30, 30, 35), transp = 0.2, life = 1.1 })
		S.anim(0.85, function(a)
			if not (u.alive and u.root) then
				return
			end
			local m = muzzleOf(u)
			local s = 0.6 + 1.0 * S.ease.back(a)
			lens.Size = Vector3.new(0.1, s, s)
			ring.Size = Vector3.new(0.12, s + 0.2, s + 0.2)
			local cf = CFrame.lookAt(m + dirv * 0.8, m + dirv * 2) * CFrame.Angles(0, math.pi / 2, 0)
			lens.CFrame = cf
			ring.CFrame = cf * CFrame.new(-0.05, 0, 0)
		end, function()
			S.remove(lens)
			S.remove(ring)
		end)
		-- la mira segue il bersaglio per un attimo, poi si blocca: da li' laser sulla linea (0,5 s, l'avviso)
		S.seq({
			{ 0.35, function()
				if not (u.alive and u.root) then
					return
				end
				from0 = muzzleOf(u)
				if first and first.alive then
					goal = G.pos(first)
				end
				local dd = goal - from0
				if dd.Magnitude > 1 then
					dirv = dd.Unit
				end
				for i = 0, 2 do
					G.after(i * 0.17, function()
						if u.alive and u.root then
							S.fx("line", { from = muzzleOf(u), to = from0 + dirv * 60, c = LASER, w = 0.06 })
						end
					end, "laser")
				end
				S.warn(S.ground(goal), 2.5, 0.5, LASER)
			end },
		})
		S.seq({
			{ 0.85, function()
				if not (u.alive and u.root) then
					return
				end
				local m = muzzleOf(u)
				S.fx("muzzle", { pos = m, c = GOLD })
				S.say(u.model, "BANG!", GOLD, 0.5)
				-- attraversa fino a 3 nemici in fila (lungo la linea segnata)
				local a = m
				local b = from0 + dirv * 70
				local list = G.targets(u.team, (a + b) / 2, 40)
				local hits = {}
				for i = 1, #list do
					local t = list[i].u
					if G.hitDist(t, a, b) <= 1.4 + (t.radius or 1) then
						hits[#hits + 1] = { t = t, d = (G.pos(t) - a).Magnitude }
					end
				end
				table.sort(hits, function(x, y)
					return x.d < y.d
				end)
				local stop = b
				for i = 1, math.min(3, #hits) do
					local t = hits[i].t
					-- ogni nemico attraversato fa un po' meno danno
					S.hitOne(u, t, (14 - (i - 1) * 3) * k, { knock = 25, fx = item.fx, bag = w })
					S.fx("beamhit", { pos = G.pos(t), c = c })
					S.show("label", t, { tx = (i == 1) and "CENTRO!" or "E " .. tostring(i) .. "!", c = GOLD })
					if i == 3 then
						stop = G.pos(t)
					end
				end
				S.fx("line", { from = m, to = stop, c = c, w = 0.3, big = true })
				-- scia di luce che resta un attimo nell'aria
				local len = (stop - m).Magnitude
				local trail = S.part({ size = Vector3.new(0.15, 0.15, len), cf = CFrame.lookAt((m + stop) / 2, stop), color = c, neon = true, transp = 0.2, life = 0.8 })
				S.fade(trail, 0.7)
				-- il bossolo vola via e tintinna
				local shell = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.2, 0.2), color = BRASS, mat = "Metal", life = 2 })
				local sideV = Vector3.new(-dirv.Z, 0, dirv.X)
				local p0 = u.root.Position + UP * 1.2
				local p1 = S.ground(p0 + sideV * 3 - Vector3.new(dirv.X, 0, dirv.Z) * 1.5) + UP * 0.1
				S.fly(shell, p0, p1, 0.5, 2.5, function()
					S.say(p1 + UP * 1.5, "TINK!", BRASS, 0.6)
					S.fade(shell, 0.8)
				end, 4)
			end },
		})
		item.ready = G.now() + 1.5
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return snipe(ps, item, w)
		end,
	}
end
