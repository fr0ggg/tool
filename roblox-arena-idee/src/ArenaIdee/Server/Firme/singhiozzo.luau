-- SINGHIOZZO (stella J, move): i saltelli "HIC!" restano. In piu' il singhiozzo e' CONTAGIOSO: dalla tua
-- bocca parte una bollicina rosa che vola sul nemico. Ora singhiozza lui: a ogni "HIC!" (prima si accende
-- il cerchio rosa sotto i piedi) fa un saltello senza volerlo e una bolla gli scoppia addosso. Al terzo
-- dietro di lui si alza un lenzuolo-fantasma: "BUH!", lo spavento che fa passare il singhiozzo... e il volo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 200)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local BLACK = Color3.fromRGB(25, 25, 30)

	local function contagio(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		S.say(u.model, "HIC! ...PRENDI!", c, 0.8)
		local bub = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, mat = "Glass", transp = 0.35, life = 1 })
		S.fly(bub, u.root.Position + UP * 2.5, G.pos(e) + UP * 2, 0.45, 3, function()
			S.fx("pop", { c = c, pos = bub.Position, r = 2 })
			S.remove(bub)
		end)
		-- un "HIC!": cerchio, poi saltello involontario con la bolla che scoppia
		local function hic(n)
			if not (u.alive and e.alive) then
				return
			end
			local P = S.ground(G.pos(e))
			S.warn(P, 4, 0.6, c)
			G.after(0.6, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 4, (2 + n) * k, { up = 10 + n * 3, knock = 2, fx = item.fx, bag = bag })
				S.fx("pop", { c = c, pos = P + UP * 2.5, r = 2 + n * 0.6 })
				S.show("label", P + UP * (5 + n), { tx = "HIC!", c = c, size = 0.8 + n * 0.15 })
			end, "singhiozzo")
		end
		S.seq({
			{ 0.45, function() hic(1) end },
			{ 1.05, function() hic(2) end },
			{ 1.6, function()
				if not (u.alive and e.alive) then
					return
				end
				-- il fantasma-lenzuolo sale da terra dietro al nemico
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				local B = P + d * 2.5
				local head = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = WHITE, life = 2 })
				local skirt = S.part({ shape = "Cylinder", size = Vector3.new(3, 3, 3), color = WHITE, life = 2 })
				local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.8, 0.6), color = BLACK, life = 2 })
				local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.8, 0.6), color = BLACK, life = 2 })
				local side = Vector3.new(-d.Z, 0, d.X)
				local st = { h = -3, sway = 0 }
				S.loop(function(dt, t)
					if not head.Parent then
						return false
					end
					local base = B + UP * st.h + side * math.sin(t * 6) * st.sway
					local face = CFrame.lookAt(base, base - d)
					skirt.CFrame = face * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
					head.CFrame = face * CFrame.new(0, 3, 0)
					eyeL.CFrame = face * CFrame.new(-0.6, 3.3, -1.3)
					eyeR.CFrame = face * CFrame.new(0.6, 3.3, -1.3)
					return true
				end, 2)
				S.anim(0.5, function(a)
					st.h = -3 + 3.5 * S.ease.out(a)
					st.sway = a * 0.6
				end)
				S.warn(P, 5, 0.7, c)
				S.say(P + UP * 5, "HIC... ?", c, 0.6)
				G.after(0.7, function()
					if not u.alive then
						return
					end
					S.say(head, "BUH!", WHITE, 0.8)
					S.show("label", P + UP * 7, { tx = "BUH!", c = WHITE, size = 1.4 })
					S.shake(P, 0.6)
					S.anim(0.15, function(a)
						st.h = 0.5 + a * 1.5
					end)
					S.hit(u, P, 5, 8 * k, { knock = 34, up = 16, stun = 0.4, fx = item.fx, bag = bag })
					S.show("sparkle", P + UP * 3, { c = PINK, n = 10 })
					for _, p in ipairs({ head, skirt, eyeL, eyeR }) do
						S.fade(p, 0.5)
					end
				end, "singhiozzo")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			contagio(ps, item)
		end,
	}
end
