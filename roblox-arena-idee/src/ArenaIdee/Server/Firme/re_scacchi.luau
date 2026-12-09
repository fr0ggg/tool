-- RE DEGLI SCACCHI (stella O, summon): il re fa un passo alla volta e tutti i nemici vogliono catturare lui,
-- come sempre. Ma quando un nemico gli arriva vicino il re grida "ARROCCO!": dietro di lui spunta da terra
-- una TORRE, sotto il nemico si accende il cerchio e i due si scambiano di posto con un salto incrociato.
-- Il re scivola di lato al sicuro ("DI LATO, DI LATO!"), la torre gli vola sopra la testa e piomba sul
-- nemico. Resta li' un attimo come un muretto, poi crolla in mattoncini: "CASTELLO CHIUSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 70, 60)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local IVORY = Color3.fromRGB(245, 240, 225)

	local function castle(me, t, rec)
		if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or IVORY
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		S.hold(me, 2.6)
		local d = G.flatDir(me.pos, G.pos(t))
		local side = Vector3.new(-d.Z, 0, d.X)
		local back = S.ground(me.pos - d * 3)
		local rook = S.prop("toy", "chess_rook", { cW, cG }, 3.4)
		S.remove(rook, 2.9)
		S.place(rook, S.face(back - UP * 3.4, d))
		S.fx("uproot", { pos = back, r = 1.5 })
		S.anim(0.3, function(a)
			if rook.Parent then
				S.place(rook, S.face(back - UP * 3.4 * (1 - S.ease.back(a)), d))
			end
		end)
		S.say(me.model, "ARROCCO!", cG, 0.8)
		local P
		G.after(0.4, function()
			if not (t.alive and S.alive(rec)) then
				return
			end
			P = S.ground(G.pos(t))
			S.warn(P, 3.2, 0.7, RED)
			S.say(rook, "TOCCA A ME!", RED, 0.6)
		end, "arrocco avviso")
		G.after(0.5, function()
			if not (P and rook.Parent and S.alive(rec)) then
				return
			end
			-- la torre vola sopra il re
			S.fly(rook, back, P, 0.6, 7, function()
				if not S.alive(rec) then
					return
				end
				S.place(rook, S.face(P, d))
				S.fx("quake", { pos = P, r = 4 })
				S.show("label", P + UP * 6, { tx = "TUNF!", c = cG, size = 1 })
				S.hit(me, P, 3.2, 10 * k, { knock = 35, stun = 0.4, fx = item.fx, bag = rec })
			end)
			-- il re scivola di lato
			if me.alive then
				local from = me.pos
				local to = S.ground(from + side * 4)
				S.say(me.model, "DI LATO, DI LATO!", cW, 0.6)
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, S.ease.inOut(a)))
						me.hover = 1.5 * 4 * a * (1 - a)
					end
				end, function()
					me.hover = 0
				end)
			end
		end, "arrocco scambio")
		G.after(2.3, function()
			if not (rook.Parent and P) then
				return
			end
			S.show("props", P + UP * 2, { mode = "cube", c = cW, c2 = cG, n = 10, size = 0.5 })
			S.show("label", P + UP * 5, { tx = "CASTELLO CHIUSO!", c = cW, size = 0.8 })
			S.fade(rook, 0.5)
		end, "arrocco crollo")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 22,
				pause = 2.6,
				fn = function(me, t)
					return castle(me, t, rec)
				end,
			}
		end,
	}
end
