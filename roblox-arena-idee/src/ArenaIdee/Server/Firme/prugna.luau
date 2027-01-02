-- PRUGNA (stella J, buff): la corsa velocissima resta. In piu' la pancia brontola ("BRLLLUP...") e sopra
-- la testa si riempie la barra URGENZA. Davanti a te spunta un cartello con la freccia "DI LA'!" e a terra
-- si segna la corsia viola fino al nemico: parti come un razzo gridando "PERMESSO! PERMESSO!" e travolgi
-- chi sta in mezzo, che gira come una trottola. In fondo ti fermi di colpo: "...falso allarme."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLUM = Color3.fromRGB(110, 50, 140)
	local INK = Color3.fromRGB(60, 40, 110)
	local SIGN = Color3.fromRGB(250, 240, 220)
	local POLE = Color3.fromRGB(120, 120, 130)

	local function rush(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PLUM
		local c = G.fxColor(item.fx, cP)
		S.say(u.model, "BRLLLUP...", cP, 0.7)
		S.show("meter", u.model, { tx = "URGENZA", c = cP, dur = 1 })
		S.show("glyphs", G.pos(u) + UP * 1.5, { tx = "~", c = cP, n = 4, mode = "rise" })
		local A, B, d
		local sign, board, arrow
		S.seq({
			{ 0.25, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 40)
				A = S.ground(G.pos(u))
				d = e and G.flatDir(A, G.pos(e)) or S.dir(u, ps.aim)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				local len = e and math.clamp((G.pos(e) - A).Magnitude + 7, 14, 28) or 22
				B = S.ground(A + d * len)
				-- il cartello con la freccia
				local sp = S.ground(A + d * 3 + Vector3.new(-d.Z, 0, d.X) * 2.5)
				sign = S.part({ size = Vector3.new(0.3, 4, 0.3), color = POLE, mat = "Metal", life = 2.2, cf = CFrame.new(sp + UP * 2) })
				board = S.part({ size = Vector3.new(0.2, 1.4, 3), color = SIGN, life = 2.2, cf = CFrame.lookAt(sp + UP * 4, sp + UP * 4 + d) * CFrame.Angles(0, math.pi / 2, 0) })
				arrow = S.part({ shape = "Wedge", size = Vector3.new(0.25, 1, 1.4), color = cP, life = 2.2, cf = CFrame.lookAt(sp + UP * 4 + d * 1.9, sp + UP * 4 + d * 3) * CFrame.Angles(-math.pi / 2, 0, 0) })
				S.say(board, "DI LA'!", cP, 0.8)
				S.anim(0.25, function(a)
					if board.Parent then
						board.CFrame = CFrame.lookAt(sp + UP * 4, sp + UP * 4 + d) * CFrame.Angles(0, math.pi / 2, math.sin(a * 12) * 0.1)
					end
				end)
				-- la corsia (avviso)
				S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = 2.4 })
				S.warn(A:Lerp(B, 0.5), 2.6, 0.85, c)
				S.warn(B, 2.6, 0.85, c)
			end },
			{ 1.1, function()
				if not (u.alive and A and B) then
					return
				end
				S.say(u.model, "PERMESSO! PERMESSO!", cP, 0.8)
				G.motion(u, "dash", d * ((B - A).Magnitude / 0.45), 0.45)
				-- la scia viola che travolge (segue la corsia anche se il corpo frena prima)
				local blur = S.part({ shape = "Ball", size = Vector3.new(3, 4, 3), color = cP, transp = 0.55, neon = true, life = 0.7 })
				local seen = {}
				local last = A + UP * 2
				local tPuff = 0
				S.anim(0.45, function(a, dt)
					local p = A:Lerp(B, a) + UP * 2
					if blur.Parent then
						blur.CFrame = CFrame.new(p)
					end
					if u.alive then
						local hit = S.sweep(u, last, p, 2.6, 8 * k, { knock = 26, fx = item.fx, bag = bag }, seen)
						for i = 1, #hit do
							S.status(hit[i], "confuse", 1.5, 1, u)
							S.show("label", G.pos(hit[i]) + UP * 4, { tx = "SPLAT!", c = cP, size = 0.9 })
							S.show("glyphs", G.pos(hit[i]) + UP * 3, { tx = "@", c = INK, n = 4, mode = "spin" })
						end
					end
					last = p
					tPuff = tPuff + (dt or 0)
					if tPuff > 0.08 then
						tPuff = 0
						S.show("smoke", p - UP * 1.5, { c = cP, n = 1, r = 0.8 })
					end
				end, function()
					S.fade(blur, 0.2)
				end)
			end },
			{ 1.7, function()
				if not (u.alive and B) then
					return
				end
				S.fx("poof", { pos = B + UP, r = 2.5, c = cP })
				S.say(u.model, "...falso allarme.", SIGN, 1)
				S.fade(sign, 0.3)
				S.fade(board, 0.3)
				S.fade(arrow, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rush(ps, item)
		end,
	}
end
