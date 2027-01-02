-- CAMICIA (stella Q, shield): la camicia inamidata fa da muro davanti a te come sempre. Ma e' cosi' inamidata
-- che anche le MANICHE stanno dritte come righelli: si alzano in verticale ai due lati, "CROC... CROC...",
-- mentre per terra si accendono due cerchi accanto al nemico. Poi calano giu' una alla volta come sbarre,
-- "TAC!" la sinistra e "TAC!" la destra, e per finire i due polsini si chiudono su di lui: "ABBOTTONATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(248, 248, 252)
	local SKY = Color3.fromRGB(150, 200, 240)
	local BUTTON = Color3.fromRGB(230, 225, 210)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or WHITE
		local c2 = item.colors[2] or SKY
		local c = G.fxColor(item.fx, c2)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local sl = {}
		for i = 1, 2 do
			local s = (i == 1) and -1 or 1
			local hinge = O + d * 2.5 + side * s * 2.6 + UP * 4
			local tip = P + side * s * 1.6 + UP * 1
			local len = math.max(4, (tip - hinge).Magnitude)
			sl[i] = {
				hinge = hinge, tip = tip, len = len, s = s, down = 0, cuff = 0,
				arm = S.part({ size = Vector3.new(1.3, 1.3, len), color = c1, mat = "Fabric", transp = 1, life = L }),
				cuffp = S.part({ size = Vector3.new(1.7, 1.7, 1.2), color = c2, mat = "Fabric", transp = 1, life = L }),
				btn = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = BUTTON, transp = 1, life = L }),
			}
		end
		S.loop(function()
			if not sl[1].arm.Parent then
				return false
			end
			for i = 1, 2 do
				local m = sl[i]
				-- direzione: dritta in alto (down = 0) fino alla punta accanto al nemico (down = 1)
				local toTip = (m.tip - m.hinge).Unit
				local dir = UP:Lerp(toTip, math.max(m.down, 0.03))
				if dir.Magnitude < 0.01 then
					dir = UP
				end
				dir = dir.Unit
				local mid = m.hinge + dir * (m.len / 2)
				local cf = CFrame.lookAt(mid, mid + dir)
				m.arm.CFrame = cf
				m.arm.Transparency = 0
				local cp = m.hinge + dir * m.len - side * m.s * m.cuff * 1.1
				m.cuffp.CFrame = CFrame.lookAt(cp, cp + dir)
				m.cuffp.Transparency = 0
				m.btn.CFrame = CFrame.new(cp + UP * 0.9)
				m.btn.Transparency = 0
			end
			return true
		end, L)
		S.say(O + d * 3 + UP * 8, "CROC... CROC...", c2, 0.9)
		S.warn(sl[1].tip - UP, 3, 0.95, c)
		S.warn(sl[2].tip - UP, 3, 1.3, c)
		local function chop(i, t0)
			G.after(t0, function()
				S.anim(0.15, function(a)
					sl[i].down = a * a
				end, function()
					if not u.alive then
						return
					end
					local T = S.ground(sl[i].tip)
					S.show("label", T + UP * 6, { tx = "TAC!", c = c1, size = 1.1 })
					S.fx("thud", { pos = T, r = 2.5 })
					S.hit(u, T, 3, 5 * k, { knock = 8, stun = 0.4, fx = item.fx, bag = bag })
				end)
			end, "camicia manica")
		end
		chop(1, 0.8)
		chop(2, 1.15)
		G.after(1.4, function()
			S.warn(P, 2.8, 0.6, c)
		end, "camicia avviso polsini")
		G.after(1.75, function()
			S.anim(0.25, function(a)
				sl[1].cuff = a
				sl[2].cuff = a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6.5, { tx = "ABBOTTONATO!", c = c2, size = 1.2 })
				S.fx("pop", { c = c1, pos = P + UP, r = 2.5 })
				S.hit(u, P, 2.8, 7 * k, { knock = 28, up = 10, stun = 0.6, fx = item.fx, bag = bag })
				for i = 1, 2 do
					for _, p in ipairs({ sl[i].arm, sl[i].cuffp, sl[i].btn }) do
						if p.Parent then
							S.fade(p, 0.4)
						end
					end
				end
			end)
		end, "camicia polsini")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "camicia")
		end,
	}
end
