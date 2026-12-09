-- MENTA (stella Q, aura): il tuo alito fresco alla menta gela chi ti sta attorno, come sempre. In piu'
-- sopra il nemico compare una MENTINA gigante ancora nella carta: "UNA MENTINA?". Le codine della carta
-- girano, "CRIC CRAC!", la carta vola via e la caramella bianca a righe verdi gli cade addosso piatta,
-- girando come una moneta (il cerchio e' l'avviso): "TUNC!". A terra comincia a frizzare e sbuffa un anello
-- di freschezza che gela tutto attorno: "FRESCHEZZAAA!". Poi si scioglie piano piano: "SCIOLTA...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 250, 248)
	local MINT = Color3.fromRGB(90, 220, 170)
	local FOIL = Color3.fromRGB(200, 240, 230)

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cM = item.colors[1] or MINT
			local c = G.fxColor(item.fx, cM)
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local L = 3.2
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 6, 6), color = WHITE, mat = "SmoothPlastic", life = L })
				local stripes = {}
				for i = 1, 3 do
					stripes[i] = S.part({ size = Vector3.new(5.6, 1.25, 0.45), color = cM, life = L })
				end
				local wrap = S.part({ shape = "Cylinder", size = Vector3.new(1.5, 6.4, 6.4), color = FOIL, mat = "Glass", transp = 0.55, life = L })
				local tails = {}
				for i = 1, 2 do
					tails[i] = S.part({ shape = "Wedge", size = Vector3.new(1.2, 1.6, 2.2), color = FOIL, mat = "Glass", transp = 0.4, life = L })
				end
				local st = { y = 15, spin = 0, wob = 0, s = 1, twist = 0, wrapped = true }
				S.loop(function(dt, t)
					if not disc.Parent then
						return false
					end
					local F = CFrame.new(P + UP * st.y) * CFrame.Angles(st.wob * math.sin(t * 25), st.spin, st.wob * math.cos(t * 25))
					disc.Size = Vector3.new(1.2 * st.s, 6 * st.s, 6 * st.s)
					disc.CFrame = F * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 3 do
						stripes[i].Size = Vector3.new(5.6 * st.s, 1.25 * st.s, 0.45)
						stripes[i].CFrame = F * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, 0.45 * st.s, 0) * CFrame.Angles(math.pi / 2, 0, 0)
					end
					if st.wrapped then
						wrap.CFrame = F * CFrame.Angles(0, 0, math.pi / 2)
						for i = 1, 2 do
							local sgn = (i == 1) and 1 or -1
							tails[i].CFrame = F * CFrame.new(sgn * 4, 0, 0) * CFrame.Angles(st.twist * sgn, 0, 0) * CFrame.Angles(0, sgn * math.pi / 2, 0)
						end
					end
					return u.alive
				end, L)
				S.say(P + UP * 18, "UNA MENTINA?", cM, 0.6)
				S.warn(P, 3.8, 1.2, c)
				S.seq({
					{ 0.3, function()
						S.show("label", P + UP * 18, { tx = "CRIC CRAC!", c = FOIL, size = 0.9 })
						S.anim(0.25, function(a)
							st.twist = a * 6
						end, function()
							st.wrapped = false
							S.fly(wrap, wrap.Position, wrap.Position + UP * 4 + Vector3.new(3, 0, 2), 0.4, 2)
							S.fly(tails[1], tails[1].Position, tails[1].Position + Vector3.new(6, 2, 0), 0.4, 2)
							S.fly(tails[2], tails[2].Position, tails[2].Position + Vector3.new(-6, 2, 0), 0.4, 2)
							S.fade(wrap, 0.4)
							S.fade(tails[1], 0.4)
							S.fade(tails[2], 0.4)
						end)
					end },
					{ 0.6, function()
						S.anim(0.6, function(a)
							st.y = 15 - 14.4 * a * a
							st.spin = st.spin + 0.4
						end)
					end },
					{ 1.2, function()
						if not u.alive then
							return
						end
						st.wob = 0.12
						S.show("label", P + UP * 6, { tx = "TUNC!", c = cM, size = 1.2 })
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 3.8, 6 * k, { stun = 0.5, fx = item.fx, bag = bag })
						S.warn(P, 8, 0.7, c)
						S.show("smoke", P + UP, { c = WHITE, n = 5 })
						S.anim(0.7, function(a)
							st.wob = 0.12 * (1 - a)
						end)
					end },
					{ 1.9, function()
						if not u.alive then
							return
						end
						S.say(P + UP * 6, "FRESCHEZZAAA!", cM, 0.7)
						S.show("ring", P + UP, { c = cM, r = 8, n = 3 })
						S.fx("nova", { c = c, pos = P, r = 8 })
						local _, list = S.hit(u, P, 8, 6 * k, { knock = 14, fx = item.fx, bag = bag })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "slow", 1.5)
						end
					end },
					{ 2.2, function()
						S.say(P + UP * 4, "SCIOLTA...", WHITE, 0.6)
						S.anim(0.8, function(a)
							st.s = 1 - 0.85 * a
							st.y = 0.6 - 0.4 * a
						end, function()
							S.remove(disc)
							for i = 1, 3 do
								S.remove(stripes[i])
							end
						end)
					end },
				})
			end, "menta")
		end,
	}
end
