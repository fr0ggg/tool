-- GUARDIANO DELLO ZOO (stella R, summon): accanto al nemico spunta il cancello dello zoo e il guardiano
-- fischia: "FIIIT! E' L'ORA DELLA PARATA!". Lungo la striscia accesa (l'avviso) sfilano gli animali piu'
-- allegri dello zoo: l'elefante a passo di marcia che spintona chi trova, il pinguino che fa la scivolata
-- di pancia, e in fondo un leoncino. Il leoncino si ferma davanti al nemico, prova a ruggire, "GRRR...",
-- ma gli esce un "MIAO!" e gli salta in braccio per le coccole, buttandolo a gambe all'aria. "BRAVI TUTTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(40, 130, 70)
	local SIGN = Color3.fromRGB(250, 220, 90)
	local GREY = Color3.fromRGB(150, 150, 160)
	local SPAN = 24

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.8
			rec.expires = G.now() + 4.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cO = item.colors[1] or Color3.fromRGB(230, 150, 60)
				local cM = item.colors[2] or Color3.fromRGB(140, 90, 50)
				local c = G.fxColor(item.fx, SIGN)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local lane = Vector3.new(-d.Z, 0, d.X)
				local G0 = P - lane * (SPAN / 2)
				local L = 4.3
				for j = -1, 1, 2 do
					local post = S.part({ size = Vector3.new(0.8, 6, 0.8), color = GREEN, mat = "Wood", life = L })
					post.CFrame = S.face(G0 + d * j * 3 + UP * 3, lane)
				end
				local bar = S.part({ size = Vector3.new(7.5, 1.4, 0.4), color = SIGN, life = L })
				bar.CFrame = CFrame.fromMatrix(G0 + UP * 6.4, d, UP)
				S.part({ size = Vector3.new(3, 0.12, SPAN), cf = CFrame.lookAt(P + UP * 0.1, P + lane + UP * 0.1), color = c, neon = true, transp = 0.55, life = 2.6 })
				S.say(G0 + UP * 8, "FIIIT! E' L'ORA DELLA PARATA!", GREEN, 0.9)
				local ele = S.prop("quad", "elephant", { GREY, GREY }, 3.6)
				local pen = S.prop("bird", "penguin", { Color3.fromRGB(30, 30, 35), Color3.fromRGB(250, 250, 250) }, 1.8)
				local cub = S.prop("quad", "lion", { cO, cM }, 1.4)
				local list = { ele, pen, cub }
				for i = 1, 3 do
					S.remove(list[i], L)
				end
				local st = { s = -1, cub = nil, slide = 0 }
				local seenE, seenP = {}, {}
				local lastE, lastP = G0, G0
				local function at(s)
					return G0 + lane * s
				end
				S.loop(function(dt, t)
					if not ele.Parent then
						return false
					end
					local se, sp = st.s, st.s - 5
					local sc = st.cub or (st.s - 10)
					S.place(ele, S.face(at(se) + UP * math.abs(math.sin(t * 8)) * 0.4, lane))
					S.place(pen, S.face(at(sp) + UP * (0.3 + st.slide * 0.2), lane) * CFrame.Angles(-st.slide * 1.3, 0, 0))
					if not st.pounce then
						S.place(cub, S.face(at(sc) + UP * math.abs(math.sin(t * 12)) * 0.5, lane))
					end
					if st.s > 0 and u.alive and S.alive(rec) then
						local pe, pp = at(se), at(sp)
						S.sweep(u, lastE + Vector3.new(0, 3, 0), pe + Vector3.new(0, 3, 0), 2.5, 6 * k, { knock = 14, fx = item.fx, bag = rec }, seenE)
						if sp > 0 then
							S.sweep(u, lastP + Vector3.new(0, 3, 0), pp + Vector3.new(0, 3, 0), 2, 3 * k, { knock = 5, slow = 1.5, fx = item.fx, bag = rec }, seenP)
							lastP = pp
						end
						lastE = pe
					end
					return true
				end, L)
				S.seq({
					{ 0.7, function()
						S.anim(1.8, function(a)
							st.s = -1 + (SPAN + 1) * a
							if st.s - 10 >= SPAN / 2 - 3 and not st.cub then
								st.cub = SPAN / 2 - 3
							end
						end)
					end },
					{ 1.2, function()
						S.say(ele, "PASSO DI MARCIA!", GREY, 0.6)
					end },
					{ 1.7, function()
						st.slide = 1
						S.say(pen, "SCIVOLATA!", Color3.fromRGB(250, 250, 250), 0.6)
					end },
					{ 2.25, function()
						S.say(cub, "GRRR...", cO, 0.5)
						S.warn(P, 3, 0.65, c)
					end },
					{ 2.6, function()
						S.say(cub, "MIAO!", cO, 0.6)
						st.pounce = true
						local from = at(st.cub or (SPAN / 2 - 3))
						S.anim(0.3, function(a)
							if cub.Parent then
								S.place(cub, S.face(from:Lerp(P, a) + UP * math.sin(a * math.pi) * 3, lane))
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "COCCOLE!", c = Color3.fromRGB(255, 130, 170), size = 1.2 })
							S.show("sparkle", P + UP * 2, { c = Color3.fromRGB(255, 130, 170), n = 8 })
							S.hit(u, P, 3, 6 * k, { knock = 6, up = 12, stun = 0.4, fx = item.fx, bag = rec })
						end)
					end },
					{ 3.4, function()
						S.say(G0 + UP * 8, "BRAVI TUTTI!", GREEN, 0.7)
					end },
				})
			end, "guardiano_zoo")
		end,
	}
end
